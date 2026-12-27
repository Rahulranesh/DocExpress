#!/bin/bash
# ==============================================================================
# DocExpress Automated iOS Release & TestFlight Deployment Pipeline
# ==============================================================================
# Usage:
#   ./release-ios.sh           # Bumps build number (e.g., 1.0.9+26 -> 1.0.9+27)
#   ./release-ios.sh 1.1.0     # Overrides version & bumps build (e.g., 1.1.0+27)
# ==============================================================================
set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

echo "🚀 Starting Automated iOS Release Pipeline..."

# 1. Load Environment Credentials from .env.ios
if [ -f ".env.ios" ]; then
    echo "🔑 Loading credentials from .env.ios..."
    export $(grep -v '^#' .env.ios | xargs)
fi

API_KEY="${APP_STORE_CONNECT_API_KEY:-H25Q842VZ9}"
ISSUER_ID="${APP_STORE_CONNECT_ISSUER_ID:-432585b3-3e1f-478e-875e-664a1092867f}"

if [ -z "$API_KEY" ] || [ -z "$ISSUER_ID" ]; then
    echo "❌ Error: APP_STORE_CONNECT_API_KEY or APP_STORE_CONNECT_ISSUER_ID not set."
    exit 1
fi

# 2. Verify Private Key file exists
PRIMARY_KEY_PATH="$HOME/.appstoreconnect/private_keys/AuthKey_${API_KEY}.p8"
FALLBACK_KEY_PATH="$HOME/.private_keys/AuthKey_${API_KEY}.p8"

if [ ! -f "$PRIMARY_KEY_PATH" ] && [ ! -f "$FALLBACK_KEY_PATH" ]; then
    echo "❌ Error: Private key file missing!"
    echo "Expected location: $PRIMARY_KEY_PATH"
    exit 1
fi

# Ensure key is available in ~/.private_keys as well for xcrun altool
mkdir -p "$HOME/.private_keys"
mkdir -p "$HOME/.appstoreconnect/private_keys"
if [ -f "$PRIMARY_KEY_PATH" ] && [ ! -f "$FALLBACK_KEY_PATH" ]; then
    cp "$PRIMARY_KEY_PATH" "$FALLBACK_KEY_PATH"
elif [ -f "$FALLBACK_KEY_PATH" ] && [ ! -f "$PRIMARY_KEY_PATH" ]; then
    cp "$FALLBACK_KEY_PATH" "$PRIMARY_KEY_PATH"
fi

echo "✅ App Store Connect API Key verified: AuthKey_${API_KEY}.p8"

# 3. Automatically increment build number in pubspec.yaml
CURRENT_VERSION_LINE=$(grep "^version:" pubspec.yaml | head -n 1)
CURRENT_VER=$(echo "$CURRENT_VERSION_LINE" | sed -E 's/version: ([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)/\1/')
CURRENT_BUILD=$(echo "$CURRENT_VERSION_LINE" | sed -E 's/version: ([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)/\2/')

NEW_BUILD=$((CURRENT_BUILD + 1))

if [ -n "$1" ]; then
    NEW_VER="$1"
else
    NEW_VER="$CURRENT_VER"
fi

NEW_VERSION_STRING="${NEW_VER}+${NEW_BUILD}"

echo "📌 Bumping version: $CURRENT_VER+$CURRENT_BUILD  ➡️  $NEW_VERSION_STRING"
sed -i '' "s/version: .*/version: ${NEW_VERSION_STRING}/" pubspec.yaml

# 4. Run Flutter dependencies
echo "📦 Running flutter pub get..."
flutter pub get

# 5. Build iOS Release Archive & Export IPA (Obfuscated to eliminate AST/binary fingerprint similarities)
echo "🔨 Cleaning previous build artifacts..."
rm -rf build/ios/ipa build/ios/archive/Runner.xcarchive
mkdir -p build/ios/debug_symbols
flutter build ipa --release --obfuscate --split-debug-info=build/ios/debug_symbols || true

echo "📦 Exporting IPA with App Store Connect credentials..."
xcodebuild -exportArchive \
  -archivePath build/ios/archive/Runner.xcarchive \
  -exportPath build/ios/ipa \
  -exportOptionsPlist ios/ExportOptions.plist \
  -allowProvisioningUpdates \
  -authenticationKeyPath "$PRIMARY_KEY_PATH" \
  -authenticationKeyID "$API_KEY" \
  -authenticationKeyIssuerID "$ISSUER_ID"

IPA_PATH=$(ls build/ios/ipa/*.ipa 2>/dev/null | head -n 1)

if [ ! -f "$IPA_PATH" ]; then
    echo "❌ Error: Compiled IPA file not found in build/ios/ipa/"
    exit 1
fi

echo "✅ IPA Built Successfully: $IPA_PATH"

# 6. Upload to App Store Connect / TestFlight via xcrun altool
echo "📤 Uploading binary to App Store Connect / TestFlight..."
xcrun altool --upload-app \
    --type ios \
    -f "$IPA_PATH" \
    --apiKey "$API_KEY" \
    --apiIssuer "$ISSUER_ID"

echo ""
echo "🎉 ==========================================================================="
echo "🎉 SUCCESS: Version $NEW_VERSION_STRING successfully uploaded to TestFlight!"
echo "🎉 ==========================================================================="
