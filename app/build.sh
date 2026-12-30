#!/bin/zsh
# Builds "Daily Wallpaper 2027.app" next to this folder.
set -e
cd "${0:A:h}"; A="../Daily Wallpaper 2027.app"; T=$(mktemp -d)
mkdir -p "$A/Contents/MacOS" "$A/Contents/Resources" $T/i.iconset
E=../engine; swiftc -O main.swift Painter.swift Spaces.swift Restore.swift $E/{kit,palettes,dark,fit,scenes,approved,year}.swift -o "$A/Contents/MacOS/DailyWallpaper"
swiftc icon.swift -o $T/icon && $T/icon $T/i.png
for s in 16 32 128 256 512; do sips -z $s $s $T/i.png --out $T/i.iconset/icon_${s}x${s}.png >/dev/null; sips -z $((s*2)) $((s*2)) $T/i.png --out $T/i.iconset/icon_${s}x${s}@2x.png >/dev/null; done
iconutil -c icns $T/i.iconset -o "$A/Contents/Resources/AppIcon.icns"
cp $E/quotes.txt $E/specials.txt "$A/Contents/Resources/"; rm -rf "$A/Contents/Resources/Wallpapers" "$A/Contents/Resources/WallpapersDark"   # version 2 draws the images itself
cat > "$A/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.daisy.daily-wallpaper-2027</string><key>CFBundleName</key><string>Daily Wallpaper 2027</string>
<key>CFBundleExecutable</key><string>DailyWallpaper</string><key>CFBundleIconFile</key><string>AppIcon</string><key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>2.3</string><key>CFBundleVersion</key><string>7</string><key>LSMinimumSystemVersion</key><string>14.0</string><key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force --sign - "$A"; codesign --verify --deep "$A" && echo "built and signed"
