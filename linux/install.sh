#!/bin/bash
# Installs DayCal for the current user on Omarchy. Run it again to update. Undo with uninstall.sh.
set -euo pipefail
here=$(dirname "$(realpath "$0")")
id=daycal.wallpaper
plugins=$HOME/.config/omarchy/plugins
target=$plugins/$id
units=$HOME/.config/systemd/user
hooks=$HOME/.config/omarchy/hooks/theme-set.d
state=$HOME/.local/state/daycal
stop() { echo "$*" >&2; exit 1; }

command -v omarchy >/dev/null || stop "DayCal needs Omarchy."
font=${DAYCAL_FONT:-/usr/share/fonts/gsfonts/NimbusSans-Regular.otf}
[[ -f $font ]] || stop "DayCal needs the font Nimbus Sans. Install it first with: omarchy pkg add gsfonts"

"$here/build.sh"

# Put the new version together beside the old one, then swap, so a failure halfway changes nothing.
new=$(mktemp -d)
trap 'rm -rf "$new"' EXIT
cp -r "$here/plugin/." "$new/"
install -m 755 "$here/build/draw" "$new/draw"
mkdir "$new/texts"
cp "$here/../engine/quotes.txt" "$here/../engine/specials.txt" "$new/texts/"
omarchy plugin validate "$new"

mkdir -p "$plugins" "$units" "$hooks" "$state/backup"
# Omarchy adds the bar item to this file, so keep a copy from before the first install.
bar=$HOME/.config/omarchy/shell.json
[[ ! -f $bar || -e $state/backup/shell.json ]] || cp "$bar" "$state/backup/shell.json"

rm -rf "$target"
cp -r "$new" "$target"
chmod 755 "$target"
install -m 644 "$here/system/daycal.service" "$here/system/daycal.timer" "$units/"
install -m 755 "$here/system/20-daycal" "$hooks/20-daycal"

systemctl --user daemon-reload
systemctl --user enable daycal.service
systemctl --user enable --now daycal.timer
"$target/daycal" refresh
omarchy-shell shell rescanPlugins >/dev/null
omarchy bar put "$id"
echo "DayCal is installed. Its menu is behind the new icon in the bar."
