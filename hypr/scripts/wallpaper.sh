#!/bin/bash
# wallpaper.sh — set wallpaper with awww.
#   restore        re-apply last wallpaper (or a random one if none)
#   random         pick a random wallpaper
#   pick           choose via rofi (thumbnail grid)

wall_dir="$HOME/Pictures/Wallpapers"
current="${XDG_CACHE_HOME:-$HOME/.cache}/hypr/current_wallpaper"
params=(--transition-fps 120 --transition-type any --transition-duration 1 --transition-bezier .28,.58,.99,.37)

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
    awww img "$1" "${params[@]}" && ln -sf "$1" "$current"
}

case "${1:-restore}" in
    restore)
        if [[ -e "$current" ]]; then apply "$(readlink -f "$current")"
        else apply "${pics[RANDOM % ${#pics[@]}]}"; fi
        ;;
    random)
        apply "${pics[RANDOM % ${#pics[@]}]}"
        ;;
    pick)
        choice=$(for p in "${pics[@]}"; do
                     n=$(basename "$p"); printf '%s\0icon\x1f%s\n' "${n%.*}" "$p"
                 done | rofi -dmenu -i -p "Wallpaper" -theme ~/.config/rofi/grid.rasi)
        [[ -z "$choice" ]] && exit 0
        for p in "${pics[@]}"; do
            n=$(basename "$p")
            [[ "${n%.*}" == "$choice" ]] && { apply "$p"; exit; }
        done
        notify-send "Wallpaper" "Not found: $choice"
        exit 1
        ;;
    *)
        echo "usage: wallpaper.sh [restore|random|pick]" >&2
        exit 2
        ;;
esac
