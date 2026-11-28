#!/bin/bash

if [ -z "$XDG_PICTURES_DIR" ] ; then
    XDG_PICTURES_DIR="$HOME/Pictures"
fi

sound_file="/usr/share/sounds/freedesktop/stereo/screen-capture.oga"
save_dir="$XDG_PICTURES_DIR/Screenshots"
save_file=$(date +'hyprland_screenshot_%y%m%d_%H%M%S.png')
temp_screenshot="/tmp/screenshot.png" # Satty can also read from stdin, but using a temp file fits your current script structure

mkdir -p "$save_dir"

ss_sound() {
    paplay "$sound_file"
}

# screenshot.sh full|area — picked from the Quickshell screenshot menu (Print).
case "$1" in
    full)
        grimblast copysave screen "$temp_screenshot" && ss_sound && \
        satty --filename "$temp_screenshot" --output-filename "$save_dir/$save_file" --early-exit
        ;;
    area)  # drag to snip an area, or click a window
        grimblast --freeze copysave area "$temp_screenshot" && ss_sound && \
        satty --filename "$temp_screenshot" --output-filename "$save_dir/$save_file" --early-exit
        ;;
    *)
        echo "usage: screenshot.sh full|area" >&2
        exit 2
        ;;
esac

# Remove the temp file if it still exists after satty processed it
[[ -f "$temp_screenshot" ]] && rm -f "$temp_screenshot"

# Check if the final saved file exists
if [ -f "$save_dir/$save_file" ] ; then
    notify-send "Screenshot saved in" "$save_dir" -i "$save_dir/$save_file" -r 91190 -t 5000
fi

