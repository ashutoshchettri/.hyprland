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

# grimblast needs hyprctl, so other compositors use grim + slurp.
capture() {  # capture full|area FILE
    if [[ -n $HYPRLAND_INSTANCE_SIGNATURE ]]; then
        if [[ $1 == full ]]; then grimblast copysave screen "$2"; else grimblast --freeze copysave area "$2"; fi
    elif [[ -n $MANGO_INSTANCE_SIGNATURE && $1 == full ]]; then
        grim -o "$(mmsg get all-monitors | jq -r '.monitors[] | select(.active).name')" "$2" && wl-copy <"$2"
    elif [[ $1 == full ]]; then
        grim -o "$(niri msg --json focused-output | jq -r .name)" "$2" && wl-copy <"$2"
    else
        grim -g "$(slurp)" "$2" && wl-copy <"$2"
    fi
}

# screenshot.sh full|area — picked from the Quickshell screenshot menu (Print).
case "$1" in
    full)
        capture full "$temp_screenshot" && ss_sound && \
        satty --filename "$temp_screenshot" --output-filename "$save_dir/$save_file" --early-exit
        ;;
    area)  # drag to snip an area, or click a window
        capture area "$temp_screenshot" && ss_sound && \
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

