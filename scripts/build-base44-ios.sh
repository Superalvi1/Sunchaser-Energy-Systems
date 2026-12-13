#!/usr/bin/env bash
# Build the Sunchaser CRM iPhone app (same Base44 shell as Android 1.0.20).
# Runs on macOS with Xcode 26+. Signing uses your Apple Developer team.
#   APPLE_TEAM_ID=XXXXXXXXXX bash scripts/build-base44-ios.sh          -> signed .xcarchive + .ipa
#   bash scripts/build-base44-ios.sh --simulator                       -> unsigned simulator build (check only)
set -euo pipefail
cd "$(dirname "$0")/.."

npm ci --prefix mobile-runtime --ignore-scripts --no-audit --no-fund
if [ ! -e node_modules ]; then ln -s mobile-runtime/node_modules node_modules; fi
./mobile-runtime/node_modules/.bin/cap sync ios

PROJECT=ios/App/App.xcodeproj
if [ "${1:-}" = "--simulator" ]; then
  xcodebuild -project "$PROJECT" -scheme App -configuration Release \
    -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' \
    CODE_SIGNING_ALLOWED=NO build
  exit 0
fi

: "${APPLE_TEAM_ID:?Set APPLE_TEAM_ID to your 10-character Apple Developer Team ID}"
OUT=ios/App/output
rm -rf "$OUT" && mkdir -p "$OUT"
xcodebuild -project "$PROJECT" -scheme App -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$OUT/App.xcarchive" \
  -allowProvisioningUpdates DEVELOPMENT_TEAM="$APPLE_TEAM_ID" archive
cat > "$OUT/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>teamID</key><string>${APPLE_TEAM_ID}</string>
  <key>signingStyle</key><string>automatic</string>
</dict></plist>
PLIST
xcodebuild -exportArchive -archivePath "$OUT/App.xcarchive" \
  -exportOptionsPlist "$OUT/ExportOptions.plist" -exportPath "$OUT" -allowProvisioningUpdates
echo "IPA: $(ls "$OUT"/*.ipa)"
echo "Upload it with Xcode Organizer or the Transporter app, then add it to TestFlight."
