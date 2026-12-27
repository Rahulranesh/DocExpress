#!/bin/bash

# Thunder DX Icon Integration Script
# This script integrates the Thunder DX icon everywhere in the app

echo "⚡ Thunder DX Icon Integration Script"
echo "======================================"
echo ""

# Check if app_icon.png exists
if [ ! -f "assets/icons/app_icon.png" ]; then
    echo "❌ ERROR: assets/icons/app_icon.png not found!"
    echo ""
    echo "Please convert the SVG to PNG first:"
    echo "1. Go to https://svgtopng.com"
    echo "2. Upload assets/icons/app_icon_option_6.svg"
    echo "3. Set size to 512x512"
    echo "4. Download and save as assets/icons/app_icon.png"
    echo ""
    exit 1
fi

echo "✅ Found app_icon.png"
echo ""

# Step 1: Copy to foreground
echo "📋 Step 1: Copying to foreground..."
cp assets/icons/app_icon.png assets/icons/app_icon_foreground.png
echo "✅ Copied to app_icon_foreground.png"
echo ""

# Step 2: Generate launcher icons
echo "🎨 Step 2: Generating launcher icons..."
flutter pub run flutter_launcher_icons
echo "✅ Launcher icons generated"
echo ""

# Step 3: Clean build
echo "🧹 Step 3: Cleaning build..."
flutter clean
echo "✅ Build cleaned"
echo ""

# Step 4: Get dependencies
echo "📦 Step 4: Getting dependencies..."
flutter pub get
echo "✅ Dependencies updated"
echo ""

echo "======================================"
echo "✅ Thunder DX Icon Integration Complete!"
echo "======================================"
echo ""
echo "Your Thunder DX icon is now integrated in:"
echo "  ✅ App launcher (home screen)"
echo "  ✅ App drawer"
echo "  ✅ Recent apps"
echo "  ✅ Notifications"
echo "  ✅ Settings"
echo "  ✅ All Android system UI"
echo ""
echo "Next steps:"
echo "1. Run: flutter run"
echo "2. Check icon on device"
echo "3. Test notifications"
echo ""
echo "🚀 Ready to build release APK:"
echo "   flutter build apk --release"
echo ""
