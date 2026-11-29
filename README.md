# Senior Permanent Navigation Bar

A permanent, high-contrast 3-button Android navigation bar (**BACK**, **HOME**, **APPS**) with a 1-tap **HIDE/NAV** toggle, built specifically for elderly parents and people with low vision or **diabetic retinopathy**.

![Senior Navigation Bar Preview](image.jpeg)


---

## Why This App Exists

Stock Android and Samsung navigation bars are thin, low-contrast, and **auto-hide** inside full-screen apps like YouTube. For seniors with blurred vision, floaters, or reduced contrast sensitivity, locating hidden system buttons is difficult.

This lightweight open-source tool anchors a glare-free, always-visible navigation bar at the bottom of the screen so essential controls stay within easy reach.

---

## Key Features

- **Never Auto-Hides:** Uses Android's `TYPE_ACCESSIBILITY_OVERLAY` to stay visible across all apps, including full-screen YouTube videos.
- **High-Contrast Low-Vision Design:** Bold yellow (`#FFD600`) labels and icons on a pure black (`#000000`) background for maximum clarity without screen glare.
- **Minimal 3-Button Layout + Collapse Toggle:**
  - **BACK:** Triggers system back navigation.
  - **HOME:** Returns directly to the home screen.
  - **APPS:** Navigates home and automatically opens the Samsung One UI / Android App Drawer.
  - **▼ HIDE / ▲ NAV:** Collapses the bar into a compact corner pill whenever you need to tap an app button right at the bottom edge of the screen.
- **Tactile Haptic Feedback:** Vibrates on every press to confirm the tap without needing to double-check the screen.
- **100% Offline & Private:** Requests **no internet permission**, contains zero ads, and collects zero user data.

---

## Step-by-Step Installation & Setup Guide

Because this app is installed outside the Google Play Store and uses Android's Accessibility API to perform Back/Home actions, Android 13/14+ and Samsung One UI require a quick one-time security approval.

### Step 1: Download the APK
Download `senior_nav_bar.apk` from the [**Releases**](https://github.com/rahul-chamoli/fixed-large-navigation/releases) page (or from the latest workflow run under the **Actions** tab).

### Step 2: Install the APK (Bypass Google Play Protect Block)
When installing a sideloaded Accessibility app, Google Play Protect may show **"App blocked to protect your device"** without an *Install anyway* button. To install safely:
1. Open the **Google Play Store** app.
2. Tap your **Profile icon** (top-right) → **Play Protect** → **Settings (gear icon)**.
3. Temporarily turn **OFF** **Scan apps with Play Protect** (confirm with your PIN/fingerprint).
4. Open your file manager (**My Files**) and install `senior_nav_bar.apk`.
5. **Important:** Immediately return to **Play Store → Play Protect → Settings** and turn **Scan apps with Play Protect** back **ON**.

### Step 3: Allow Restricted Settings
If you open Accessibility settings right away, Android will show **"App was denied access"**. Unlock it first:
1. Open your phone's **Settings → Apps → Senior Nav Bar**.
2. Tap the **3 dots (⋮)** in the top-right corner and select **Allow restricted settings** (confirm with your PIN/fingerprint).
   *(Note: If the 3-dot menu does not appear, first try Step 4 once so the system registers the restricted attempt, then return to App Info.)*

### Step 4: Turn On the Accessibility Service
1. Open phone **Settings → Accessibility → Installed apps**.
2. Tap **Senior Permanent Nav Bar**.
3. Switch the toggle **ON** and tap **Allow** on the confirmation prompt.
4. The black-and-yellow navigation bar will immediately appear at the bottom of your screen.

### Step 5: Recommended Samsung Galaxy Settings
- **Prevent Background Killing:** Go to **Settings → Apps → Senior Nav Bar → Battery** and select **Unrestricted** so Samsung One UI never puts the bar to sleep.
- **Avoid Screen Overlap:** Go to **Settings → Display → Navigation bar** and keep **Buttons** selected so apps reserve bottom padding properly.

---

## Build From Source

This project combines a Flutter setup dashboard with a native Kotlin `AccessibilityService` and compiles via a single script (`build-nav.sh`):

```bash
chmod +x build-nav.sh
./build-nav.sh
