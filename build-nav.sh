#!/usr/bin/env bash
set -e

if ! command -v flutter >/dev/null 2>&1; then
  echo "Error: Flutter PATH me nahi mila."
  exit 1
fi

rm -rf senior_nav
flutter create --org com.vayu --platforms android senior_nav
cd senior_nav

mkdir -p android/app/src/main/res/values \
         android/app/src/main/res/xml \
         android/app/src/main/kotlin/com/vayu/senior_nav

cat << 'EOF' > android/app/src/main/res/values/strings.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">Senior Nav Bar</string>
    <string name="accessibility_service_description">Permanent high-contrast navigation bar (Back, Home, App Drawer) for low vision.</string>
</resources>
EOF

cat << 'EOF' > android/app/src/main/res/xml/accessibility_service_config.xml
<?xml version="1.0" encoding="utf-8"?>
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeWindowStateChanged"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:accessibilityFlags="flagDefault"
    android:canPerformGestures="true"
    android:description="@string/accessibility_service_description"
    android:notificationTimeout="100" />
EOF

cat << 'EOF' > android/app/src/main/AndroidManifest.xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.VIBRATE" />

    <application
        android:label="Senior Nav Bar"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <meta-data
                android:name="io.flutter.embedding.android.NormalTheme"
                android:resource="@style/NormalTheme" />
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <service
            android:name=".SeniorNavAccessibilityService"
            android:exported="true"
            android:label="Senior Permanent Nav Bar"
            android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE">
            <intent-filter>
                <action android:name="android.accessibilityservice.AccessibilityService" />
            </intent-filter>
            <meta-data
                android:name="android.accessibilityservice"
                android:resource="@xml/accessibility_service_config" />
        </service>

        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>

    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT" />
            <data android:mimeType="text/plain" />
        </intent>
    </queries>
</manifest>
EOF

cat << 'EOF' > android/app/src/main/kotlin/com/vayu/senior_nav/SeniorNavAccessibilityService.kt
package com.vayu.senior_nav

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.Path
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView

class SeniorNavAccessibilityService : AccessibilityService() {

    private var windowManager: WindowManager? = null
    private var rootContainer: FrameLayout? = null
    private var fullBar: LinearLayout? = null
    private var miniPill: TextView? = null
    private var windowParams: WindowManager.LayoutParams? = null

    private val barHeightDp = 54

    override fun onServiceConnected() {
        super.onServiceConnected()
        setupPermanentNavBar()
    }

    @SuppressLint("InlinedApi")
    private fun setupPermanentNavBar() {
        if (rootContainer != null) return

        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager

        val container = FrameLayout(this)

        val bar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setBackgroundColor(Color.parseColor("#000000"))
            val pad = dpToPx(3)
            setPadding(pad, pad, pad, pad)
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                dpToPx(barHeightDp)
            )
        }

        val backBtn = createHighContrastButton("⬅ BACK", 1f) {
            vibrateFeedback()
            performGlobalAction(GLOBAL_ACTION_BACK)
        }

        val homeBtn = createHighContrastButton("⌂ HOME", 1f) {
            vibrateFeedback()
            performGlobalAction(GLOBAL_ACTION_HOME)
        }

        val appsBtn = createHighContrastButton("⊞ APPS", 1f) {
            vibrateFeedback()
            openSamsungAppDrawer()
        }

        val hideBtn = createHighContrastButton("▼ HIDE", 0.65f) {
            vibrateFeedback()
            setCollapsedState(true)
        }

        bar.addView(backBtn)
        bar.addView(homeBtn)
        bar.addView(appsBtn)
        bar.addView(hideBtn)

        val pillBg = GradientDrawable().apply {
            setColor(Color.parseColor("#000000"))
            setStroke(dpToPx(2), Color.parseColor("#FFD600"))
            cornerRadius = dpToPx(12).toFloat()
        }

        val pill = TextView(this).apply {
            text = "▲ NAV"
            gravity = Gravity.CENTER
            setTextColor(Color.parseColor("#FFD600"))
            setTextSize(TypedValue.COMPLEX_UNIT_DIP, 15f)
            typeface = Typeface.DEFAULT_BOLD
            background = pillBg
            visibility = View.GONE
            layoutParams = FrameLayout.LayoutParams(dpToPx(86), dpToPx(44)).apply {
                val m = dpToPx(4)
                setMargins(m, m, m, m)
            }
            setOnClickListener {
                vibrateFeedback()
                setCollapsedState(false)
            }
        }

        container.addView(bar)
        container.addView(pill)

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            dpToPx(barHeightDp),
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.BOTTOM
        }

        rootContainer = container
        fullBar = bar
        miniPill = pill
        windowParams = params

        windowManager?.addView(rootContainer, windowParams)
    }

    private fun setCollapsedState(collapsed: Boolean) {
        val params = windowParams ?: return
        val root = rootContainer ?: return

        if (collapsed) {
            fullBar?.visibility = View.GONE
            miniPill?.visibility = View.VISIBLE
            params.width = WindowManager.LayoutParams.WRAP_CONTENT
            params.height = WindowManager.LayoutParams.WRAP_CONTENT
            params.gravity = Gravity.BOTTOM or Gravity.END
        } else {
            miniPill?.visibility = View.GONE
            fullBar?.visibility = View.VISIBLE
            params.width = WindowManager.LayoutParams.MATCH_PARENT
            params.height = dpToPx(barHeightDp)
            params.gravity = Gravity.BOTTOM
        }
        windowManager?.updateViewLayout(root, params)
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun createHighContrastButton(label: String, weight: Float, onClickAction: () -> Unit): TextView {
        val normalBg = GradientDrawable().apply {
            setColor(Color.parseColor("#121212"))
            setStroke(dpToPx(2), Color.parseColor("#FFD600"))
            cornerRadius = dpToPx(8).toFloat()
        }

        val pressedBg = GradientDrawable().apply {
            setColor(Color.parseColor("#FFD600"))
            setStroke(dpToPx(2), Color.parseColor("#FFFFFF"))
            cornerRadius = dpToPx(8).toFloat()
        }

        return TextView(this).apply {
            text = label
            gravity = Gravity.CENTER
            setTextColor(Color.parseColor("#FFD600"))
            setTextSize(TypedValue.COMPLEX_UNIT_DIP, 15f)
            typeface = Typeface.DEFAULT_BOLD
            background = normalBg

            val params = LinearLayout.LayoutParams(
                0,
                LinearLayout.LayoutParams.MATCH_PARENT,
                weight
            ).apply {
                val margin = dpToPx(2)
                setMargins(margin, 0, margin, 0)
            }
            layoutParams = params

            setOnTouchListener { v, event ->
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> {
                        v.background = pressedBg
                        (v as TextView).setTextColor(Color.parseColor("#000000"))
                    }
                    MotionEvent.ACTION_UP -> {
                        v.background = normalBg
                        (v as TextView).setTextColor(Color.parseColor("#FFD600"))
                        onClickAction()
                    }
                    MotionEvent.ACTION_CANCEL -> {
                        v.background = normalBg
                        (v as TextView).setTextColor(Color.parseColor("#FFD600"))
                    }
                }
                true
            }
        }
    }

    private fun openSamsungAppDrawer() {
        performGlobalAction(GLOBAL_ACTION_HOME)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            Handler(Looper.getMainLooper()).postDelayed({
                val metrics = resources.displayMetrics
                val startX = metrics.widthPixels / 2f
                val startY = metrics.heightPixels * 0.72f
                val endY = metrics.heightPixels * 0.28f

                val swipePath = Path().apply {
                    moveTo(startX, startY)
                    lineTo(startX, endY)
                }

                val gestureBuilder = GestureDescription.Builder()
                gestureBuilder.addStroke(GestureDescription.StrokeDescription(swipePath, 0L, 140L))
                dispatchGesture(gestureBuilder.build(), null, null)
            }, 280L)
        }
    }

    private fun vibrateFeedback() {
        val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
            manager.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createOneShot(55, VibrationEffect.DEFAULT_AMPLITUDE))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(55)
        }
    }

    private fun dpToPx(dp: Int): Int {
        return TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            dp.toFloat(),
            resources.displayMetrics
        ).toInt()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {}

    override fun onInterrupt() {}

    override fun onUnbind(intent: Intent?): Boolean {
        removeNavBar()
        return super.onUnbind(intent)
    }

    override fun onDestroy() {
        removeNavBar()
        super.onDestroy()
    }

    private fun removeNavBar() {
        rootContainer?.let {
            windowManager?.removeView(it)
            rootContainer = null
        }
    }
}
EOF

cat << 'EOF' > android/app/src/main/kotlin/com/vayu/senior_nav/MainActivity.kt
package com.vayu.senior_nav

import android.content.ComponentName
import android.content.Intent
import android.provider.Settings
import android.text.TextUtils
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.vayu.senior_nav/control"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isServiceEnabled" -> result.success(isAccessibilityServiceEnabled())
                "openAccessibilitySettings" -> {
                    val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    result.success(true)
                }
                "openBatterySettings" -> {
                    val intent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val expectedComponent = ComponentName(this, SeniorNavAccessibilityService::class.java)
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false

        val colonSplitter = TextUtils.SimpleStringSplitter(':')
        colonSplitter.setString(enabledServices)
        while (colonSplitter.hasNext()) {
            val componentName = colonSplitter.next()
            val enabledComponent = ComponentName.unflattenFromString(componentName)
            if (enabledComponent != null && enabledComponent == expectedComponent) {
                return true
            }
        }
        return false
    }
}
EOF

cat << 'EOF' > lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const SeniorNavApp());
}

class SeniorNavApp extends StatelessWidget {
  const SeniorNavApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
      home: const SetupHomePage(),
    );
  }
}

class SetupHomePage extends StatefulWidget {
  const SetupHomePage({super.key});

  @override
  State<SetupHomePage> createState() => _SetupHomePageState();
}

class _SetupHomePageState extends State<SetupHomePage> with WidgetsBindingObserver {
  static const platform = MethodChannel('com.vayu.senior_nav/control');
  bool _isEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkStatus();
    }
  }

  Future<void> _checkStatus() async {
    try {
      final bool status = await platform.invokeMethod('isServiceEnabled');
      setState(() => _isEnabled = status);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Senior Navigation Bar',
          style: TextStyle(color: Color(0xFFFFD600), fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isEnabled ? Colors.greenAccent : const Color(0xFFFFD600),
                  width: 2.5,
                ),
              ),
              child: Text(
                _isEnabled
                    ? 'STATUS: ACTIVE (Bar Screen Par Fixed Hai)'
                    : 'STATUS: OFF (Neeche Button Se On Karein)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _isEnabled ? Colors.greenAccent : const Color(0xFFFFD600),
                ),
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () => platform.invokeMethod('openAccessibilitySettings'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD600),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                '1. Accessibility Service On Karein',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => platform.invokeMethod('openBatterySettings'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFFD600),
                side: const BorderSide(color: Color(0xFFFFD600), width: 2),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                '2. Battery Unrestricted Set Karein',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
EOF

flutter pub get
flutter build apk --release
cp build/app/outputs/flutter-apk/app-release.apk ../senior_nav_bar.apk
echo "DONE: Ready APK saved at $(realpath ../senior_nav_bar.apk)"
