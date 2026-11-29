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
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_
