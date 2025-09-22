#!/usr/bin/env bash

#wallpaper directory
WALLPAPER_DIR="$HOME/Pictures/WallPapers" 

# Launch rofi
PREVIEW=true \
rofi  -config /home/kshiyo/.config/rofi/wall_theme.rasi\
    -show filebrowser \
    -filebrowser-command '/home/kshiyo/scripts/set-wallpaper.sh' \
    -filebrowser-directory "$WALLPAPER_DIR" \
    -filebrowser-sorting-method mtime \
    -selected-row 1 >/dev/null
