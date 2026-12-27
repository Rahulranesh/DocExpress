# 🚀 Build Release APK & Bundle for Play Store

## 📦 What You'll Get

1. **Release APK** - For direct installation and testing
2. **App Bundle (AAB)** - For Play Store upload (recommended)

---

## ✅ Pre-Build Checklist

- [x] Thunder DX icon integrated
- [x] Real ads enabled (no test ads)
- [x] Version updated to 1.0.4+12
- [x] Signing key configured
- [ ] Test app thoroughly
- [ ] Check all features work
- [ ] Verify no crashes

---

## 🔨 Build Commands

### Option 1: Build Both (Recommended)

```bash
cd flutter_app

# Clean first
flutter clean
flutter pub get

# Build Release APK
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

### Option 2: Build APK Only

```bash
cd flutter_app
flutter clean
flutter pub get
flutter build apk --release
```

### Option 3: Build App Bundle Only

```bash
cd flutter_app
flutter clean
flutter pub get
flutter build appbundle --release
```

---

## 📍 Output Locations

After building, you'll find:

### Release APK:
```
flutter_app/build/app/outputs/flutter-apk/app-release.apk
```

### App Bundle:
```
flutter_app/build/app/outputs/bundle/release/app-release.aab
```

---

## 📊 File Sizes (Approximate)

- **APK**: ~50-80 MB (universal, works on all devices)
- **AAB**: ~40-60 MB (Play Store optimizes per device)

---

## 🎯 What to Upload to Play Store

**Use App Bundle (AAB)** - Google Play requires AAB for new apps.

Benefits:
- Smaller download size for users
- Optimized per device
- Required by Play Store
- Better compression

---

## 🧪 Test Release APK Before Upload

```bash
# Install release APK on device
cd flutter_app
flutter install build/app/outputs/flutter-apk/app-release.apk
```

Or manually:
1. Copy `app-release.apk` to your phone
2. Install it
3. Test all features
4. Check Thunder DX icon appears
5. Verify ads work
6. Test notifications

---

## 📋 Play Store Upload Checklist

### Required Assets:

1. **App Bundle** ✅
   - `app-release.aab`

2. **App Icon** ✅
   - 512x512 PNG
   - Already have: `assets/icons/app_icon.png`

3. **Feature Graphic** ⚠️
   - 1024x500 PNG
   - Need to create (see below)

4. **Screenshots** ⚠️
   - Minimum 2, maximum 8
   - 1080x1920 or 1440x2560
   - Need to capture

5. **App Title** ✅
   ```
   DocXpress: PDF Scanner & Edit
   ```

6. **Short Description** ✅
   ```
   Scan, convert, compress & edit PDFs, images & documents. Fast & easy!
   ```

7. **Full Description** ✅
   - See `PLAYSTORE_OPTIMIZATION.md`

8. **Privacy Policy URL** ⚠️
   - Need to host `privacy-policy.html`

9. **Content Rating** ✅
   - Everyone

10. **Category** ✅
    - Productivity

---

## 🎨 Create Feature Graphic (1024x500)

Use Canva or Figma:

1. Create 1024x500 canvas
2. Add Thunder DX icon on left
3. Add "DocXpress" text in center
4. Add tagline: "Scan. Convert. Compress."
5. Use Ocean blue gradient background
6. Export as PNG

---

## 📸 Capture Screenshots

On your device:

```bash
# Run app
cd flutter_app
flutter run --release

# Then capture screens:
# Power + Volume Down
```

Capture these 8 screens:
1. Home screen with features
2. Document scanner
3. PDF conversion
4. File management
5. Compression result
6. PDF merge/split
7. Notes interface
8. Settings/themes

---

## 🔐 Verify Signing

Check that APK is signed:

```bash
cd flutter_app

# Check APK signature
jarsigner -verify -verbose -certs build/app/outputs/flutter-apk/app-release.apk

# Should show "jar verified"
```

---

## 📦 Build Script (All-in-One)

Save this as `build_release.sh`:

```bash
#!/bin/bash

echo "🚀 Building DocXpress Release"
echo "=============================="
echo ""

# Clean
echo "🧹 Cleaning..."
flutter clean
flutter pub get

# Build APK
echo ""
echo "📦 Building Release APK..."
flutter build apk --release

# Build Bundle
echo ""
echo "📦 Building App Bundle..."
flutter build appbundle --release

echo ""
echo "=============================="
echo "✅ Build Complete!"
echo "=============================="
echo ""
echo "📍 Outputs:"
echo "  APK: build/app/outputs/flutter-apk/app-release.apk"
echo "  AAB: build/app/outputs/bundle/release/app-release.aab"
echo ""
echo "📊 File Sizes:"
ls -lh build/app/outputs/flutter-apk/app-release.apk
ls -lh build/app/outputs/bundle/release/app-release.aab
echo ""
echo "🎯 Next Steps:"
echo "  1. Test APK on device"
echo "  2. Create feature graphic (1024x500)"
echo "  3. Capture 8 screenshots"
echo "  4. Upload AAB to Play Store"
echo ""
```

Make executable:
```bash
chmod +x build_release.sh
./build_release.sh
```

---

## 🚨 Common Build Errors

### Error: "Execution failed for task ':image_gallery_saver:verifyReleaseResources'"

**Solution:** This is a known issue. The app will still work. You can:

1. Ignore it (app works fine)
2. Or remove `image_gallery_saver` if not using it

### Error: "Signing key not found"

**Solution:** Check `android/key.properties` exists and has correct values.

### Error: "Version conflict"

**Solution:** Update version in `pubspec.yaml` to be higher than previous.

---

## ✅ Final Checklist

Before uploading to Play Store:

- [ ] Built release APK
- [ ] Built app bundle (AAB)
- [ ] Tested APK on device
- [ ] Thunder DX icon shows correctly
- [ ] All features work
- [ ] No crashes
- [ ] Ads load properly
- [ ] Notifications work
- [ ] Created feature graphic
- [ ] Captured 8 screenshots
- [ ] Prepared app description
- [ ] Privacy policy URL ready
- [ ] Content rating completed

---

## 🎉 Ready to Publish!

Once you have:
- ✅ App Bundle (AAB)
- ✅ Feature Graphic
- ✅ Screenshots
- ✅ Descriptions

Go to:
**Google Play Console** → **Create App** → **Upload AAB**

---

## 📞 Need Help?

See these files:
- `PLAYSTORE_OPTIMIZATION.md` - Full Play Store guide
- `THUNDER_DX_ICON.md` - Icon details
- `FIX_ICON_AND_ADS.md` - Troubleshooting

**Now run the build commands! 🚀**
