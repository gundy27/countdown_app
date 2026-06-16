#!/bin/bash
# Build CountdownWidgets and install it on a connected iPhone using a free Apple ID.
#
# Prereqs (one-time):
#   1. Open Xcode > Settings > Accounts > "+" > Apple ID, and sign in with your Apple ID.
#   2. Connect your iPhone via cable and tap "Trust" on the phone.
#   3. Find your Team ID: Xcode > Settings > Accounts > select your Apple ID >
#      "Manage Certificates"/team list, or run this script with no TEAM_ID and it
#      will list candidates.
#
# Usage:
#   TEAM_ID=XXXXXXXXXX ./install_on_device.sh
#   (or just ./install_on_device.sh to auto-detect a single team)

set -euo pipefail
cd "$(dirname "$0")"

PROJECT="CountdownWidgets.xcodeproj"
SCHEME="CountdownWidgets"
DERIVED="build"

# --- Find the connected device ---
DEVICE_LINE=$(xcrun devicectl list devices 2>/dev/null | grep -iE "iphone|ipad" | grep -iv simulator | head -1 || true)
if [[ -z "$DEVICE_LINE" ]]; then
  echo "❌ No iPhone/iPad found. Connect your device via cable and tap 'Trust'."
  exit 1
fi
DEVICE_UDID=$(echo "$DEVICE_LINE" | grep -oE "[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}|[0-9A-Fa-f]{8}-[0-9A-Fa-f]{16}" | head -1)
echo "📱 Device: $DEVICE_LINE"

# --- Resolve the signing team ---
if [[ -z "${TEAM_ID:-}" ]]; then
  echo "ℹ️  No TEAM_ID provided; attempting to auto-detect from signing identities..."
  TEAM_ID=$(security find-identity -p codesigning -v 2>/dev/null | grep -oE "\(([0-9A-Z]{10})\)" | tr -d '()' | head -1 || true)
fi
if [[ -z "${TEAM_ID:-}" ]]; then
  echo "❌ Could not determine a Team ID. After adding your Apple ID in Xcode, re-run with:"
  echo "     TEAM_ID=XXXXXXXXXX ./install_on_device.sh"
  exit 1
fi
echo "🔏 Using Team ID: $TEAM_ID"

# --- Build for the device with automatic provisioning ---
echo "🔨 Building for device..."
xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Debug \
  -destination "generic/platform=iOS" \
  -derivedDataPath "$DERIVED" \
  -allowProvisioningUpdates \
  DEVELOPMENT_TEAM="$TEAM_ID" \
  CODE_SIGN_STYLE=Automatic \
  | tail -20

APP_PATH="$DERIVED/Build/Products/Debug-iphoneos/CountdownWidgets.app"
if [[ ! -d "$APP_PATH" ]]; then
  echo "❌ Build did not produce $APP_PATH"
  exit 1
fi

# --- Install ---
echo "📦 Installing to device..."
xcrun devicectl device install app --device "$DEVICE_UDID" "$APP_PATH"
echo "✅ Installed. On your iPhone: trust the developer under Settings > General > VPN & Device Management, then open 'Countdowns'."
echo "   Add widgets: long-press the home screen / lock screen > add 'Countdown' > long-press it > Edit to pick a timer."
