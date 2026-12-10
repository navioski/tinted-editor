#!/bin/bash
# Builds TINTED EDITOR into build/TintedEditor.app (no Xcode project, just swiftc).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$ROOT/build/TintedEditor.app"
SDK="$(xcrun --sdk macosx --show-sdk-path)"
SWIFTC="$(xcrun --find swiftc)"
ARCH="$(uname -m)"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "• compiling ($ARCH)…"
"$SWIFTC" -swift-version 5 -O \
  -sdk "$SDK" \
  -module-cache-path "$ROOT/build/ModuleCache" \
  -target "$ARCH-apple-macosx14.0" \
  -o "$APP/Contents/MacOS/TintedEditor" \
  "$ROOT/Sources/"*.swift

cp "$ROOT/Resources/fusion-pixel-12px-proportional-zh_hans.ttf" "$APP/Contents/Resources/"
cp "$ROOT/Resources/OFL.txt" "$APP/Contents/Resources/"
cp "$ROOT/Info.plist" "$APP/Contents/Info.plist"

if [ -f "$ROOT/Resources/AppIcon.icns" ]; then
  cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/"
  /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon" "$APP/Contents/Info.plist" >/dev/null 2>&1 || true
fi

codesign --force --sign - "$APP" >/dev/null 2>&1 || true
echo "• built $APP"
