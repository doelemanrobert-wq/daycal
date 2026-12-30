#!/bin/bash
# Removes DayCal and puts everything back: your own wallpaper, and the background of every theme.
set -uo pipefail
id=daycal.wallpaper
target=$HOME/.config/omarchy/plugins/$id
units=$HOME/.config/systemd/user
state=$HOME/.local/state/daycal

systemctl --user disable --now daycal.timer daycal.service 2>/dev/null
rm -f "$HOME/.config/omarchy/hooks/theme-set.d/20-daycal"

if [[ -x $target/daycal ]] && ! "$target/daycal" restore; then
  echo "Your previous wallpaper could not be restored, so DayCal's files are kept in $state and $target." >&2
  echo "Choose a wallpaper in Omarchy's background menu, then run this again." >&2
  exit 1
fi

if [[ -d $target ]]; then
  omarchy plugin disable "$id"
  rm -rf "$target"
  omarchy-shell shell rescanPlugins >/dev/null
fi
rm -f "$units/daycal.service" "$units/daycal.timer"
systemctl --user daemon-reload
rm -rf "$state"
echo "DayCal is removed."
