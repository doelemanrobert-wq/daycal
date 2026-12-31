#!/bin/zsh
# Builds DayCal.app next to this folder, for Apple silicon and Intel, macOS 14 and later.
set -e
cd "${0:A:h}"; ./check-network.sh; A="${1:-../DayCal.app}"; T=$(mktemp -d)
rm -rf "$A"; mkdir -p "$A/Contents/MacOS" "$A/Contents/Resources" $T/i.iconset
E=../engine; P=()
for c in arm64 x86_64; do swiftc -O -target $c-apple-macosx14.0 main.swift Mark.swift Painter.swift Spaces.swift Restore.swift Updates.swift $E/{kit,palettes,fonts,figures,figures2,patterns,calendar,compose,canvas}.swift -o $T/$c & P+=($!); done
for p in $P; do wait $p; done; lipo -create $T/arm64 $T/x86_64 -output "$A/Contents/MacOS/DayCal"
mkdir $T/m; cp icon.swift $T/m/main.swift; swiftc $T/m/main.swift Mark.swift -o $T/icon && $T/icon $T/i.png
for s in 16 32 128 256 512; do sips -z $s $s $T/i.png --out $T/i.iconset/icon_${s}x${s}.png >/dev/null; sips -z $((s*2)) $((s*2)) $T/i.png --out $T/i.iconset/icon_${s}x${s}@2x.png >/dev/null; done
iconutil -c icns $T/i.iconset -o "$A/Contents/Resources/AppIcon.icns"
cp $E/{quotes,facts,specials}.txt ../LICENSE.md ../LICENSE-ARTWORK.txt "$A/Contents/Resources/"; cp -R $E/fonts "$A/Contents/Resources/fonts"
cat > "$A/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.daisy.daycal</string><key>CFBundleName</key><string>DayCal</string>
<key>CFBundleExecutable</key><string>DayCal</string><key>CFBundleIconFile</key><string>AppIcon</string><key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>4.0</string><key>CFBundleVersion</key><string>15</string><key>LSMinimumSystemVersion</key><string>14.0</string><key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force --sign - "$A"; codesign --verify --deep "$A" && echo "built and signed"
