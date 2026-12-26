#!/bin/bash
# Builds dist/Crossfade.app and a zip of it. Needs the Xcode command line tools.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(sed -n 's/.*Crossfade v\([0-9.]*\).*/\1/p' index.html | head -1)
app=dist/Crossfade.app
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp index.html lame.min.js mac/bridge.js "$app/Contents/Resources/"
chmod 644 "$app/Contents/Resources/"*

for arch in arm64 x86_64; do
  swiftc -O -target "$arch-apple-macos13.0" -runtime-compatibility-version none mac/app.swift -o "$tmp/$arch" &
done
swiftc mac/icon.swift -o "$tmp/icon" &
for job in $(jobs -p); do wait "$job"; done
lipo -create "$tmp/arm64" "$tmp/x86_64" -output "$app/Contents/MacOS/Crossfade"
"$tmp/icon" "$tmp/Crossfade.iconset"
iconutil -c icns "$tmp/Crossfade.iconset" -o "$app/Contents/Resources/Crossfade.icns"

cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Crossfade</string>
  <key>CFBundleIdentifier</key><string>com.dejvold.crossfade</string>
  <key>CFBundleExecutable</key><string>Crossfade</string>
  <key>CFBundleIconFile</key><string>Crossfade</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>$version</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.music</string>
  <key>NSHumanReadableCopyright</key><string>Made by DejvoLD © 2026</string>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST

codesign --force --sign - "$app"
rm -f dist/Crossfade-*-mac.zip
ditto -c -k --keepParent "$app" "dist/Crossfade-$version-mac.zip"
echo "Built $app $version"
