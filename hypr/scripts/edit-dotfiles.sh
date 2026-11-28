#!/bin/bash
# Rofi menu for Quick Edit / View of Settings (SUPER E)

hypr_dir="$HOME/.config/hypr"
hypr_configs="$hypr_dir/configs"
scripts="$hypr_dir/scripts"
rofi="$HOME/.config/rofi"
quickshell="$HOME/.config/quickshell"
matugen="$HOME/.config/matugen"
foot="$HOME/.config/foot"

menu(){
  printf "Hyprland\n"
  printf "Scripts\n"
  printf "Foot\n"
  printf "Quickshell\n"
  printf "Rofi\n"
  printf "Matugen\n"
}

notify() {
    if [ -n "$(command -v code)" ]; then
        notify-send "Opening with VS Code" "$1"
        editor="code"
    elif [ -n "$(command -v nvim)" ]; then
        notify-send "Opening with Neovim" "$1"
        editor="nvim"
    else
        notify-send "Opening with Nano" "$1"
        editor="nano"  # Default to nano if neither VS Code nor Neovim is found
    fi
}

main() {
    choice=$(menu | rofi -dmenu -no-show-icons -p "Edit" -theme-str "window {width: 320px;}")

    case $choice in
        "Hyprland")
            notify "Hyprland (settings, keybinds and all)"
            $editor $hypr_configs
            ;;
        "Scripts")
            notify "Scripts (necessary scripts)"
            $editor $scripts
            ;;
        "Foot")
            notify "Foot (terminal)"
            $editor $foot
            ;;
        "Quickshell")
            notify "Quickshell (bar, launcher, panels)"
            $editor $quickshell
            ;;
        "Rofi")
            notify "Rofi (the app launcher)"
            $editor $rofi
            ;;
        "Matugen")
            notify "Matugen (wallpaper color templates)"
            $editor $matugen
            ;;
        *)
            ;;
    esac
}

main
