#!/bin/bash
# wallpaper.sh — set wallpaper with awww, or livewall (~/Projects/livewall) for a video.
#   restore        re-apply last wallpaper (or a random one if none)
#   random         pick a random wallpaper
#   set <file>     apply a specific image or video (used by the Quickshell launcher)
# A video leaves a still frame as the current wallpaper, for hyprlock, sddm and ascii-wallpaper.py.
# Every change also renders the matugen templates in ~/.config/matugen (kitty, hyprlock,
# sddm) from Elara's brand purple: the wallpaper never sets the colors.

wall_dir="$HOME/Pictures/Wallpapers"
current="${XDG_CACHE_HOME:-$HOME/.cache}/hypr/current_wallpaper"
video="$(dirname "$current")/current_video" # the lock screen plays this link
# Material standard easing (starts and ends gently); the transition type varies per change.
params=(--transition-fps 120 --transition-duration 1.4 --transition-bezier .2,0,0,1)
types=(grow outer wipe wave fade)

mkdir -p "$(dirname "$current")"

if ! pgrep -x awww-daemon >/dev/null; then
    awww-daemon &>/dev/null & disown
    until awww query &>/dev/null; do sleep 0.1; done
fi

mapfile -d '' pics < <(find "$wall_dir" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' -o -iname '*.webp' \) -print0 | sort -z)
if (( ${#pics[@]} == 0 )); then
    notify-send "Wallpaper" "No images in $wall_dir"
    exit 1
fi

apply() {
    if [[ "$(file -bL --mime-type "$1")" == video/* ]]; then
        local still
        still="$(dirname "$current")/live_wallpaper.jpg"
        ffmpeg -nostdin -v error -y -i "$1" -vf thumbnail -frames:v 1 "$still" || return
        apply "$still" || return
        ln -sfn "$1" "$video"
        "$HOME/.local/bin/livewall" "$1" &>/dev/null & disown
        sleep 1
        if kill -0 $! 2>/dev/null; then
            awww kill # on a replugged monitor its still frame could land on top of the video
        else
            notify-send "Wallpaper" "livewall could not play $(basename "$1"); showing a still frame"
        fi
        return
    fi
    pkill -x livewall
    rm -f "$video"
    awww img "$1" "${params[@]}" --transition-type "${types[RANDOM % ${#types[@]}]}" && ln -sf "$1" "$current" || return
    matugen color hex '#7C4DFF' -m dark -t scheme-tonal-spot ||
        notify-send "Wallpaper" "matugen could not render the color templates"
}

case "${1:-restore}" in
    restore)
        if [[ -e "$video" ]]; then apply "$(readlink -f "$video")"
        elif [[ -e "$current" ]]; then apply "$(readlink -f "$current")"
        else apply "${pics[RANDOM % ${#pics[@]}]}"; fi
        ;;
    random)
        apply "${pics[RANDOM % ${#pics[@]}]}"
        ;;
    set)
        if [[ ! -f "$2" ]]; then
            echo "wallpaper.sh: no such file: $2" >&2
            exit 1
        fi
        apply "$(realpath "$2")"
        ;;
    *)
        echo "usage: wallpaper.sh [restore|random|set <file>]" >&2
        exit 2
        ;;
esac
