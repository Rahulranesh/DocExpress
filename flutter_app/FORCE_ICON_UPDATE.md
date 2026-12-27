# 🔥 FORCE ICON UPDATE - Manual Steps

## The icon is cached by Android! Follow these steps:

### Method 1: Uninstall from Device (EASIEST)

1. **On your phone:**
   - Long press DocXpress app icon
   - Tap "App info" or drag to "Uninstall"
   - Uninstall the app completely

2. **Rebuild and install:**
```bash
cd flutter_app
flutter clean
flutter build apk --debug
flutter install
```

3. **Select your device (V2059)**

4. **Check home screen** - Thunder DX icon should appear!

---

### Method 2: Clear Launcher Cache

1. **On your phone:**
   - Go to Settings > Apps
   - Find your Launcher app (e.g., "System Launcher" or "Pixel Launcher")
   - Tap "Storage"
   - Tap "Clear Cache"
   - Restart phone

2. **Then reinstall:**
```bash
cd flutter_app
flutter install
```

---

### Method 3: Use Flutter Run (RECOMMENDED)

This will automatically uninstall and reinstall:

```bash
cd flutter_app
flutter run
```

Select device 1 (V2059)

---

## Why This Happens

Android caches app icons in the launcher. Even after updating the app, the old icon stays cached until:
- App is completely uninstalled
- Launcher cache is cleared
- Device is restarted

---

## Verify Icon Files

Check that Thunder DX icons were generated:

```bash
cd flutter_app
ls -la android/app/src/main/res/mipmap-*/ic_launcher.png
```

You should see 5 files with recent timestamps (Apr 11 23:07).

---

## Quick Fix Commands

```bash
# 1. Uninstall from device manually (long press > uninstall)

# 2. Then run:
cd flutter_app
flutter clean
flutter run

# 3. Select device 1 (V2059)

# 4. Wait for app to install and launch

# 5. Check home screen - Thunder DX icon! ⚡
```

---

## After Icon Updates

The Thunder DX icon will show in:
- ✅ Home screen
- ✅ App drawer
- ✅ Recent apps
- ✅ Notifications
- ✅ Settings
- ✅ All system UI

**Just uninstall first, then reinstall! 🚀**
