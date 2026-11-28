#!/bin/bash
# lock-info.sh — text for hyprlock labels.
#   battery   battery icon and percentage (empty without a battery)
#   media     playing track (empty unless something is playing)
# Output is Pango markup, so track titles are escaped.

esc() { local s=${1//&/&amp;}; s=${s//</&lt;}; printf '%s' "${s//>/&gt;}"; }

case "$1" in
    battery)
        bat=$(compgen -G '/sys/class/power_supply/BAT*' | head -1)
        [[ -z $bat ]] && exit 0
        cap=$(<"$bat/capacity")
        status=$(<"$bat/status")
        icons=(󰁺 󰁻 󰁼 󰁽 󰁾 󰁿 󰂀 󰂁 󰂂 󰁹)
        if [[ $status == Charging ]]; then
            icon=󰂄
        elif [[ $status == Full || $status == "Not charging" ]]; then
            icon=󰚥 # plugged in, held at a charge limit
        else
            icon=${icons[$(( cap >= 100 ? 9 : cap / 10 ))]}
        fi
        printf '%s  %s%%' "$icon" "$cap"
        ;;
    media)
        IFS=$'\t' read -r status title artist < <(playerctl metadata --format $'{{status}}\t{{title}}\t{{artist}}' 2>/dev/null)
        [[ $status == Playing && -n $title ]] || exit 0
        track=$title
        [[ -n $artist ]] && track+=" — $artist"
        (( ${#track} > 50 )) && track="${track:0:49}…"
        printf '󰝚  %s' "$(esc "$track")"
        ;;
    *)
        echo "usage: lock-info.sh battery|media" >&2
        exit 2
        ;;
esac
