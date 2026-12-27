# Quick Start: Firebase Notifications Setup

## 🚀 5-Minute Setup Guide

### Prerequisites
- Firebase account (free)
- Flutter installed
- Real Android/iOS device for testing

---

## Step 1: Install FlutterFire CLI (2 minutes)

```bash
# Install the CLI
dart pub global activate flutterfire_cli

# Add to PATH (macOS/Linux)
export PATH="$PATH":"$HOME/.pub-cache/bin"

# Verify installation
flutterfire --version
```

---

## Step 2: Configure Firebase (3 minutes)

```bash
# Navigate to your Flutter app
cd flutter_app

# Run configuration (this will open browser)
flutterfire configure
```

**What happens**:
1. Browser opens → Login to Firebase
2. Select or create project: "DocXpress"
3. Select platforms: Android ✓ iOS ✓
4. Confirm package name: `com.ranesh.docxpress`
5. Done! Files generated automatically

**Files created**:
- ✅ `lib/firebase_options.dart` (auto-generated)
- ✅ `android/app/google-services.json` (downloaded)
- ✅ `ios/Runner/GoogleService-Info.plist` (needs Xcode)

---

## Step 3: iOS Setup (Xcode - 1 minute)

```bash
# Open Xcode workspace
open ios/Runner.xcworkspace
```

**In Xcode**:
1. Drag `GoogleService-Info.plist` into `Runner` folder
2. Check ✓ "Copy items if needed"
3. Check ✓ "Runner" target
4. Close Xcode

---

## Step 4: Install & Run (1 minute)

```bash
# Get dependencies
flutter pub get

# Run on device
flutter run
```

**Check logs for**:
```
✅ [NOTIFICATION] Initialized successfully
🔔 [NOTIFICATION] FCM Token: ey...
```

---

## Step 5: Test It! (30 seconds)

1. Open app → Go to **Settings**
2. Enable **"Notifications"** toggle
3. Go back → Perform any conversion
4. Wait for completion
5. 🎉 **Notification appears!**

---

## That's It!

Your notifications are now working. The app will automatically notify users when:
- ✅ Jobs complete successfully
- ❌ Jobs fail with errors
- 📦 Batch operations finish

---

## Troubleshooting

### "Firebase not initialized"
```bash
cd flutter_app
flutterfire configure
```

### "Notifications not showing"
- Check: Settings → Apps → DocXpress → Notifications → Enable
- Test on real device (not emulator)
- Check notification toggle is ON in app Settings

### "google-services.json not found"
```bash
# Re-run configuration
cd flutter_app
flutterfire configure
```

---

## What's Next?

### Optional Enhancements:
- Add notification tap navigation
- Implement notification history
- Add rich notifications with actions
- Backend push notifications

### Current Features:
- ✅ Job completion notifications
- ✅ Job failure notifications
- ✅ Foreground & background support
- ✅ Settings toggle
- ✅ Android 13+ permissions
- ✅ iOS permissions

---

## Need Help?

See detailed guide: `FIREBASE_SETUP_INSTRUCTIONS.md`
See implementation details: `NOTIFICATION_IMPLEMENTATION_SUMMARY.md`

---

**Total Setup Time**: ~5-7 minutes
**Difficulty**: Easy ⭐
**Result**: Fully working notifications! 🎉
