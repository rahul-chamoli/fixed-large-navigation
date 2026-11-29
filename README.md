# Senior Permanent Navigation Bar

A permanent, extra-large, high-contrast 3-button Android navigation bar (**BACK**, **HOME**, **APPS**) designed specifically for elderly parents and people with low vision or **diabetic retinopathy**.

![Senior Navigation Bar Preview](screenshot.png)
*(Note: Upload a real photo of your phone running the bar as `screenshot.png` in this repository)*

---

## Why This App Exists

Standard Android and Samsung navigation bars are thin, low-contrast, and **automatically hide** during full-screen apps like YouTube. For seniors with blurred vision, floaters, or reduced contrast sensitivity, locating and tapping hidden stock buttons is frustrating.

This lightweight open-source utility replaces that guesswork with an always-visible, glare-free navigation bar anchored permanently at the bottom of the screen.

---

## Key Features

- **Never Auto-Hides:** Uses Android's `TYPE_ACCESSIBILITY_OVERLAY` so the bar stays fixed at the bottom of the screen across all apps, including full-screen YouTube videos.
- **High-Contrast Low-Vision UI:** Extra-tall (`86dp`) buttons with bold yellow (`#FFD600`) icons and labels on a pure black (`#000000`) background for maximum readability without screen glare.
- **Minimal 3-Button Layout:** Includes only **BACK**, **HOME**, and **APPS** (which navigates home and automatically opens the Samsung One UI / Android App Drawer)—preventing accidental taps on confusing Recent Apps screens.
- **Tactile Haptic Feedback:** Delivers a distinct vibration pulse on every press so users know their tap registered without needing to double-check the screen.
- **100% Offline & Private:** Contains **zero internet permissions**, zero ads, zero analytics, and zero background tracking.

---

## Installation Guide (Android / Samsung One UI)

Download the latest `senior_nav_bar.apk` from the [**Releases**](https://github.com/rahul-chamoli/fixed-large-navigation/releases) page and follow these one-time setup steps:

### 1. Install the APK
Because sideloaded apps that use Android Accessibility services trigger Google Play Protect warnings on Android 13/14+:
1. Open **Google Play Store → Profile Icon → Play Protect → Settings (gear icon)**.
2. Temporarily turn off **Scan apps with Play Protect**.
3. Open your file manager and install `senior_nav_bar.apk`.
4. Immediately return to **Play Protect Settings** and turn **Scan apps with Play Protect** back **ON**.

### 2. Allow Restricted Settings
1. Open phone **Settings → Apps → Senior Nav Bar**.
2. Tap the **3 dots (⋮)** in the top-right corner and select **Allow restricted settings** (confirm with your PIN/fingerprint).

### 3. Enable the Navigation Bar
1. Open **Settings → Accessibility → Installed apps → Senior Permanent Nav Bar**.
2. Turn the toggle **ON** and tap **Allow**.

### 4. Recommended Samsung Galaxy Settings
- **Prevent Background Killing:** Go to **Settings → Apps → Senior Nav Bar → Battery** and select **Unrestricted**.
- **Avoid Button Overlap:** Go to **Settings → Display → Navigation bar**, choose **Swipe gestures**, and turn off **Gesture hint** so Samsung's stock buttons do not clash with the large navigation bar.

---

## Build From Source

This repository builds a standalone release APK via a single shell script (`build-nav.sh`) combining a Flutter control dashboard with a native Kotlin `AccessibilityService`.

```bash
chmod +x build-nav.sh
./build-nav.sh