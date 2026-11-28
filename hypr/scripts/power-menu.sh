#!/bin/bash
# power-menu.sh — small rofi dropdown under the waybar power button (also SUPER+X). Toggles.
pkill -x rofi && exit 0

choice=$(printf '%s\n' "  Lock" "󰍃  Logout" "󰜉  Reboot" "  Shutdown" |
    rofi -dmenu -i -no-custom -no-show-icons -theme ~/.config/rofi/power.rasi)

case "$choice" in
    *Lock)     loginctl lock-session ;;
    *Logout)   hyprctl dispatch 'hl.dsp.exit()' ;;
    *Reboot)   systemctl reboot ;;
    *Shutdown) systemctl poweroff ;;
esac
