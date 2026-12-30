#!/bin/bash
# @vicinae.schemaVersion 1
# @vicinae.title Pause/Resume Wallpaper
# @vicinae.mode silent
# @vicinae.packageName Noctalia
# @vicinae.icon 🌙
# @vicinae.keywords ["$", "noctalia", "mpvpaper", "video"]

# wallpaper-pauser keeps the wallpaper paused while this file exists.
hold="$XDG_RUNTIME_DIR/wallpaper-paused"
if [[ -e $hold ]]; then
  rm "$hold" && msg="Wallpaper: auto"
else
  touch "$hold" && msg="Wallpaper: paused"
fi
systemctl --user kill --kill-whom=main -s USR1 wallpaper-pauser.service && echo "$msg"
