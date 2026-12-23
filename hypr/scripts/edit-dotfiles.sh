#!/bin/bash
# edit-dotfiles.sh hypr|niri|mango|scripts|kitty|quickshell|matugen
# Opens that config in VS Code, else Neovim, else nano (the last two in a terminal).
# Picked from the Quickshell edit menu (SUPER+CTRL+E).

case "$1" in
    hypr)       dir="$HOME/.config/hypr";         what="Hyprland (settings, keybinds and all)" ;;
    niri)       dir="$HOME/.config/niri";         what="niri (settings, keybinds and all)" ;;
    mango)      dir="$HOME/.config/mango";        what="mango (settings, keybinds and all)" ;;
    scripts)    dir="$HOME/.config/hypr/scripts"; what="Scripts" ;;
    kitty)      dir="$HOME/.config/kitty";        what="Kitty (terminal)" ;;
    quickshell) dir="$HOME/.config/quickshell";   what="Quickshell (bar, launcher, panels)" ;;
    matugen)    dir="$HOME/.config/matugen";      what="Matugen (wallpaper color templates)" ;;
    *)
        echo "usage: edit-dotfiles.sh hypr|niri|mango|scripts|kitty|quickshell|matugen" >&2
        exit 2
        ;;
esac

if command -v code >/dev/null; then
    notify-send "Opening with VS Code" "$what"
    code "$dir"
elif command -v nvim >/dev/null; then
    notify-send "Opening with Neovim" "$what"
    kitty --directory "$dir" nvim "$dir"
else
    notify-send "Opening with nano" "$what"
    kitty --directory "$dir" sh -c 'exec nano "$1"/*' sh "$dir"
fi
