#!/bin/bash
# wallpaper.sh — set wallpaper with awww.
#   restore        re-apply last wallpaper (or a random one if none)
#   random         pick a random wallpaper
#   set <file>     apply a specific image (used by the Quickshell launcher)
# Every change also regenerates colors with matugen: the Quickshell JSON plus the
# kitty and hyprlock templates in ~/.config/matugen.

wall_dir="$HOME/Pictures/Wallpapers"
current="${XDG_CACHE_HOME:-$HOME/.cache}/hypr/current_wallpaper"
colors="${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/colors.json"
# Material standard easing (starts and ends gently); the transition type varies per change.
params=(--transition-fps 120 --transition-duration 1.4 --transition-bezier .2,0,0,1)
types=(grow outer wipe wave fade)

mkdir -p "$(dirname "$current")" "$(dirname "$colors")"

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
    awww img "$1" "${params[@]}" --transition-type "${types[RANDOM % ${#types[@]}]}" && ln -sf "$1" "$current" || return
    # Write then rename so the shell never reads a half-written file.
    if matugen image "$1" -m dark --source-color-index 0 -t scheme-fidelity --json hex >"$colors.tmp"; then
        mv "$colors.tmp" "$colors"
    else
        rm -f "$colors.tmp"
        notify-send "Wallpaper" "matugen could not read colors from $(basename "$1")"
    fi
    pkill -USR1 -x kitty # running kitty windows reload their config (new colors)
}

case "${1:-restore}" in
    restore)
        if [[ -e "$current" ]]; then apply "$(readlink -f "$current")"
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
        apply "$2"
        ;;
    *)
        echo "usage: wallpaper.sh [restore|random|set <file>]" >&2
        exit 2
        ;;
esac
