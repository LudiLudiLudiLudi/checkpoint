#!/bin/bash
# Builds Checkpoint.app with Command Line Tools only (no Xcode). Local ad-hoc signature, no paid signing.
# Output goes to build/next/ by default so a copy that is already running is never replaced.
# Bundle id is local.eyal.checkpoint (was local.eyal.sidequest95). The app moves ~/Library/Application Support/SideQuest95 to Checkpoint on first launch,
# so it keeps the same quests, position and theme.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="${1:-build/next}"
swift build -c release --product Checkpoint
APP="$OUT/Checkpoint.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/Checkpoint "$APP/Contents/MacOS/Checkpoint"
# App icon: rendered headlessly (no window, no menu bar item), then packed with iconutil.
ICONSET="$(mktemp -d)/Checkpoint.iconset"
.build/release/Checkpoint --make-icon "$ICONSET"
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/Checkpoint.icns"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Checkpoint</string>
  <key>CFBundleDisplayName</key><string>Checkpoint</string>
  <key>CFBundleIdentifier</key><string>${CP_BUNDLE_ID:-local.eyal.checkpoint}</string>
  <key>CFBundleExecutable</key><string>Checkpoint</string>
  <key>CFBundleIconFile</key><string>Checkpoint</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.4.0</string>
  <key>CFBundleVersion</key><string>4</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$APP"
echo "Built: $(pwd)/$APP"
