#!/bin/bash
# ==============================================================================
# DocExpress iOS Automated Build & TestFlight Upload Script
# ==============================================================================
# Usage:
#   ./scripts/deploy_ios_testflight.sh
#
# With App Store Connect API Key (for zero-touch upload):
#   API_KEY_ID="XXXXXX" API_ISSUER_ID="XXXX-XXXX-XXXX" API_KEY_PATH="~/AuthKey_XXXXXX.p8" ./scripts/deploy_ios_testflight.sh
# ==============================================================================
set -e

echo "🚀 Starting Automated iOS Release & TestFlight Pipeline..."
echo "📱 Bundle ID: com.ranesh.docxpress"

# 1. Clean & fetch Flutter dependencies
echo ""
echo "📦 [1/4] Cleaning project & fetching Flutter packages..."
flutter clean
flutter pub get

# 2. CocoaPods setup
echo ""
echo "🍎 [2/4] Installing & updating iOS CocoaPods..."
cd ios
pod repo update || true
pod install
cd ..

# 3. Build Release IPA
echo ""
echo "🔨 [3/4] Compiling iOS Release IPA bundle..."
flutter build ipa --release

IPA_PATH=$(ls build/ios/ipa/*.ipa 2>/dev/null | head -n 1)

if [ -f "$IPA_PATH" ]; then
    echo "✅ IPA compiled successfully at: $IPA_PATH"
else
    echo "❌ Error: IPA file not found in build/ios/ipa/"
    exit 1
fi

# 4. Upload to App Store Connect / TestFlight
echo ""
echo "📤 [4/4] Processing App Store Connect Upload..."

if [ -n "$API_KEY_ID" ] && [ -n "$API_ISSUER_ID" ]; then
    echo "🔑 App Store Connect API Key detected ($API_KEY_ID). Uploading automatically..."
    
    # Place key in default location if path provided
    if [ -n "$API_KEY_PATH" ] && [ -f "$API_KEY_PATH" ]; then
        mkdir -p ~/.private_keys
        cp "$API_KEY_PATH" ~/.private_keys/AuthKey_${API_KEY_ID}.p8
    fi

    xcrun altool --upload-app \
        --type ios \
        -f "$IPA_PATH" \
        --apiKey "$API_KEY_ID" \
        --apiIssuer "$API_ISSUER_ID"

    echo "🎉 SUCCESS: Build uploaded to TestFlight automatically!"
else
    echo "ℹ️ App Store Connect API Key environment variables (API_KEY_ID, API_ISSUER_ID) not set."
    echo ""
    echo "✨ BUILD COMPLETED! You can upload your IPA using one of these options:"
    echo "--------------------------------------------------------------------------------"
    echo "Option 1 (Transporter App - Easiest UI):"
    echo "  1. Open Apple Transporter app from Mac App Store."
    echo "  2. Drag & drop: $IPA_PATH"
    echo ""
    echo "Option 2 (Terminal Upload with API Key):"
    echo "  API_KEY_ID=\"YOUR_KEY_ID\" API_ISSUER_ID=\"YOUR_ISSUER_ID\" ./scripts/deploy_ios_testflight.sh"
    echo "--------------------------------------------------------------------------------"
fi
