#!/usr/bin/env bash
# sddm/install.sh: install the Tidepool login screen and make it SDDM's theme.
#
# SDDM runs as its own user and cannot read your home, so this copies in the
# current wallpaper (blurred and dimmed like the lock screen), your ~/.face and
# the wallpaper's matugen colors. Run it again after changing the wallpaper.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest=/usr/share/sddm/themes/tidepool
wallpaper="${XDG_CACHE_HOME:-$HOME/.cache}/hypr/current_wallpaper"
colors="${XDG_STATE_HOME:-$HOME/.local/state}/matugen/sddm.conf"

(( EUID != 0 )) || { echo "run as your normal user (sudo is used where needed)" >&2; exit 1; }
command -v magick >/dev/null || { echo "needs imagemagick: sudo pacman -S imagemagick" >&2; exit 1; }

# The sddm template was added after matugen last ran: render it once.
if [[ ! -f $colors && -e $wallpaper ]]; then
    matugen image "$(readlink -f "$wallpaper")" -m dark --prefer saturation >/dev/null
fi

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
cp "$repo"/tidepool/{Main.qml,metadata.desktop,theme.conf} "$stage"/
mkdir "$stage/faces"
{
    [[ -f $colors ]] && cat "$colors"
    [[ -f $colors ]] || echo "[General]"
    if [[ -e $wallpaper ]]; then
        # Same look as the lock screen's MultiEffect: heavy blur, darker, mostly gray.
        magick "$(readlink -f "$wallpaper")" -delete 1--1 -resize 1920x1080^ -blur 0x24 -modulate 60,20 -quality 90 "$stage/background.jpg"
        echo 'background="background.jpg"'
    fi
} >"$stage/theme.conf.user"
[[ -f $HOME/.face ]] && magick "$HOME/.face" -delete 1--1 -resize 256x256^ -gravity center -extent 256x256 "$stage/faces/$USER.png"

sudo rm -rf "$dest"
sudo install -d -m755 "$dest"
sudo cp -r "$stage"/. "$dest"/
sudo chmod -R u=rwX,go=rX "$dest"

# /etc/sddm.conf overrides sddm.conf.d, so the theme is chosen there.
if ! grep -qx 'Current=tidepool' /etc/sddm.conf 2>/dev/null; then
    [[ -f /etc/sddm.conf ]] && sudo cp /etc/sddm.conf /etc/sddm.conf.bak
    if grep -q '^\s*Current=' /etc/sddm.conf 2>/dev/null; then
        sudo sed -i 's/^\s*Current=.*/Current=tidepool/' /etc/sddm.conf
    else
        printf '[Theme]\nCurrent=tidepool\n' | sudo tee -a /etc/sddm.conf >/dev/null
    fi
fi
echo "Tidepool installed in $dest. Preview: sddm-greeter-qt6 --test-mode --theme $dest"
