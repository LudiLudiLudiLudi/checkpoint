#!/bin/bash
# Builds SideQuest 95.app with Command Line Tools only (no Xcode). Local ad-hoc signature, no paid signing.
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -c release --product SideQuest95
APP="build/SideQuest 95.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/SideQuest95 "$APP/Contents/MacOS/SideQuest95"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>SideQuest 95</string>
  <key>CFBundleDisplayName</key><string>SideQuest 95</string>
  <key>CFBundleIdentifier</key><string>local.eyal.sidequest95</string>
  <key>CFBundleExecutable</key><string>SideQuest95</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$APP"
echo "Built: $(pwd)/$APP"
