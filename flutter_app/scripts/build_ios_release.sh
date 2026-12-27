#!/bin/bash
# ==============================================================================
# DocExpress iOS Release Build Script
# ==============================================================================
set -e

echo "🚀 Starting DocExpress iOS Release Build..."

# 1. Ensure clean environment & fetch dependencies
echo "📦 Cleaning & getting Flutter packages..."
flutter clean
flutter pub get

# 2. Update CocoaPods dependencies
echo "🍎 Installing CocoaPods..."
cd ios
pod repo update || true
pod install
cd ..

# 3. Build iOS IPA for App Store Distribution
echo "🔨 Building iOS IPA (Release mode)..."
flutter build ipa --release

echo "✅ iOS Release Build completed successfully!"
echo "📍 Output location: build/ios/ipa/DocExpress.ipa (or archive at build/ios/archive/Runner.xcarchive)"
echo "📲 You can now upload to App Store Connect via Xcode / Transporter app."
