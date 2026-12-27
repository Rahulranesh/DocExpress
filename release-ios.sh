#!/bin/bash
set -e

# Change directory to the Flutter app root directory where pubspec.yaml resides
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/pubspec.yaml" ]; then
  cd "$SCRIPT_DIR"
elif [ -f "$SCRIPT_DIR/flutter_app/pubspec.yaml" ]; then
  cd "$SCRIPT_DIR/flutter_app"
else
  echo "Error: pubspec.yaml not found."
  exit 1
fi

# Load credentials from .env.ios if present
if [ -f ".env.ios" ]; then
  export $(grep -v '^#' .env.ios | xargs)
elif [ -f "../.env.ios" ]; then
  export $(grep -v '^#' ../.env.ios | xargs)
fi

# Fallback values if not set in .env.ios
APP_STORE_CONNECT_API_KEY="${APP_STORE_CONNECT_API_KEY:-H25Q842VZ9}"
APP_STORE_CONNECT_ISSUER_ID="${APP_STORE_CONNECT_ISSUER_ID:-432585b3-3e1f-478e-875e-664a1092867f}"

KEY_FILE="$HOME/.appstoreconnect/private_keys/AuthKey_${APP_STORE_CONNECT_API_KEY}.p8"

echo "========================================================"
echo " Starting iOS Release & TestFlight Deployment Pipeline "
echo "========================================================"

# Validate Private Key File
if [ ! -f "$KEY_FILE" ]; then
  echo "Error: Private key file not found at $KEY_FILE"
  echo "Please place your AuthKey_${APP_STORE_CONNECT_API_KEY}.p8 key in ~/.appstoreconnect/private_keys/"
  exit 1
fi
echo "✓ App Store Connect API Key file verified: $KEY_FILE"

# Version & Build Number Increment
CURRENT_VERSION_LINE=$(grep '^version:' pubspec.yaml)
CURRENT_VERSION=$(echo "$CURRENT_VERSION_LINE" | sed 's/version: //' | tr -d '[:space:]')
BASE_VERSION=$(echo "$CURRENT_VERSION" | cut -d'+' -f1)
BUILD_NUMBER=$(echo "$CURRENT_VERSION" | cut -d'+' -f2)

if [ -z "$BUILD_NUMBER" ] || [ "$BUILD_NUMBER" = "$BASE_VERSION" ]; then
  BUILD_NUMBER=0
fi

NEW_BUILD_NUMBER=$((BUILD_NUMBER + 1))

if [ -n "$1" ]; then
  if [[ "$1" == *"+"* ]]; then
    NEW_VERSION="$1"
  else
    NEW_VERSION="${1}+${NEW_BUILD_NUMBER}"
  fi
else
  NEW_VERSION="${BASE_VERSION}+${NEW_BUILD_NUMBER}"
fi

echo "✓ Updating pubspec.yaml version: $CURRENT_VERSION -> $NEW_VERSION"
sed -i '' "s/^version: .*/version: ${NEW_VERSION}/" pubspec.yaml

echo "==> Running 'flutter pub get'..."
flutter pub get

echo "==> Building iOS IPA (--release)..."
flutter build ipa --release

IPA_PATH=$(find build/ios/ipa -name "*.ipa" 2>/dev/null | head -n 1)

if [ -z "$IPA_PATH" ] || [ ! -f "$IPA_PATH" ]; then
  echo "Error: IPA build output not found in build/ios/ipa"
  exit 1
fi

echo "✓ Created IPA package: $IPA_PATH"

echo "==> Uploading binary to App Store Connect / TestFlight..."
xcrun altool --upload-app \
  -f "$IPA_PATH" \
  --type ios \
  --apiKey "$APP_STORE_CONNECT_API_KEY" \
  --apiIssuer "$APP_STORE_CONNECT_ISSUER_ID"

echo "========================================================"
echo " Successfully built and uploaded version $NEW_VERSION to TestFlight! "
echo "========================================================"
