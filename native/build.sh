#!/usr/bin/env bash
# Build KiroWallpaper.app from main.swift — no Xcode project required.
# Mirrors the Kirinho build flow: swiftc -O -> assemble .app -> icns -> ad-hoc codesign.
set -euo pipefail
cd "$(dirname "$0")"

APP="KiroWallpaper"
BUNDLE="$APP.app"
ROOT=".."   # repo root: index.html + assets/

echo "==> Cleaning"
rm -rf "$BUNDLE"
mkdir -p "$BUNDLE/Contents/MacOS"
mkdir -p "$BUNDLE/Contents/Resources/web/assets/icons"

echo "==> Compiling (swiftc -O)"
swiftc -O -o "$BUNDLE/Contents/MacOS/$APP" main.swift \
  -framework Cocoa -framework WebKit

echo "==> Info.plist"
cp Info.plist "$BUNDLE/Contents/Info.plist"

echo "==> Bundling web content"
cp "$ROOT/index.html"                 "$BUNDLE/Contents/Resources/web/index.html"
cp "$ROOT/assets/kiro-ghost.png"      "$BUNDLE/Contents/Resources/web/assets/kiro-ghost.png"
cp "$ROOT/assets/icons/"*.svg         "$BUNDLE/Contents/Resources/web/assets/icons/"

echo "==> App icon"
if [[ -f icon.png ]]; then
  ICONSET="$APP.iconset"; rm -rf "$ICONSET"; mkdir "$ICONSET"
  for s in 16 32 128 256 512; do
    d=$((s*2))
    sips -z "$s" "$s" icon.png --out "$ICONSET/icon_${s}x${s}.png"     >/dev/null
    sips -z "$d" "$d" icon.png --out "$ICONSET/icon_${s}x${s}@2x.png"  >/dev/null
  done
  iconutil -c icns "$ICONSET" -o "$BUNDLE/Contents/Resources/$APP.icns"
  rm -rf "$ICONSET"
else
  echo "   (icon.png not found — skipping; run gen_icon.py to create it)"
fi

echo "==> Ad-hoc codesign"
codesign --force --deep --sign - "$BUNDLE" || echo "   (codesign skipped)"

echo "==> Done: $(pwd)/$BUNDLE"
echo "    Run:      open \"$BUNDLE\""
echo "    Install:  cp -R \"$BUNDLE\" /Applications/ && open \"/Applications/$BUNDLE\""
echo "    Quit:     menu-bar 👻 -> Sair"
