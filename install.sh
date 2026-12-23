#!/usr/bin/env bash
# install.sh: set up these dotfiles (Hyprland + Quickshell) on Arch Linux.
#
#   git clone <this repo> ~/dotfiles && ~/dotfiles/install.sh
#
# What it does:
#   1. installs the packages the configs use (pacman, plus pyprland and
#      grimblast-git from the AUR when paru or yay is present)
#   2. links hypr, niri, quickshell, matugen and pypr into ~/.config
#      (existing folders are moved to <name>.bak-<date>, never deleted)
#   3. makes kitty load the wallpaper colors
#   4. puts starter wallpapers in ~/Pictures/Wallpapers if it is empty
#   5. enables the NetworkManager, bluetooth and power-profile services
#   6. builds and starts relayd (the phone link) if the Relay repo is checked
#      out at ~/Projects/relay (or $RELAY_DIR)
#   7. optionally: closing the lid locks instead of suspending
# Safe to run again: done steps are skipped.

set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config="${XDG_CONFIG_HOME:-$HOME/.config}"

say()  { printf '\e[1;32m==>\e[0m %s\n' "$*"; }
warn() { printf '\e[1;33m==> warning:\e[0m %s\n' "$*" >&2; }
die()  { printf '\e[1;31m==> error:\e[0m %s\n' "$*" >&2; exit 1; }

(( EUID != 0 )) || die "run as your normal user, not root (sudo is used where needed)"
command -v pacman >/dev/null || die "this installer is for Arch Linux (pacman not found)"

# ---------- 1. packages ----------
packages=(
    # compositor and shell
    hyprland niri hypridle hyprlock hyprsunset quickshell polkit
    # theming: wallpaper daemon, colors from the wallpaper, font, image formats
    awww matugen ttf-jetbrains-mono-nerd qt6-imageformats
    # audio, media, visualizer
    pipewire pipewire-pulse wireplumber libpulse playerctl cava pavucontrol
    sound-theme-freedesktop
    # network, bluetooth, battery
    networkmanager nm-connection-editor bluez bluez-utils blueman upower
    # screenshots, recording, clipboard
    grim slurp satty gpu-screen-recorder wl-clipboard cliphist
    # tools the shell and binds open
    kitty yazi btop brightnessctl libnotify curl
    # Relay, the phone link: building relayd, and the file picker behind "Send files"
    rust python-gobject xdg-desktop-portal-gtk
)
# The power-profile switch talks to net.hadess.PowerProfiles: with TLP that's
# tlp-pd, otherwise power-profiles-daemon (they conflict, so pick one).
if pacman -Qq tlp &>/dev/null; then
    profiles=tlp-pd
elif pacman -Qq tuned-ppd &>/dev/null; then
    profiles=
else
    profiles=power-profiles-daemon
fi
[[ -n $profiles ]] && packages+=("$profiles")

say "Installing packages (pacman)"
sudo pacman -S --needed "${packages[@]}"

aur=(pyprland grimblast-git) # dropdown terminal / zoom / minimize binds; screenshots
helper=$(command -v paru || command -v yay || true)
if [[ -n $helper ]]; then
    say "Installing AUR packages with $(basename "$helper")"
    "$helper" -S --needed "${aur[@]}"
else
    warn "no AUR helper (paru or yay) found; install these yourself: ${aur[*]}"
fi

# ---------- 2. config links ----------
say "Linking configs into $config"
mkdir -p "$config"
stamp=$(date +%Y%m%d-%H%M%S)
for name in hypr niri quickshell matugen pypr; do
    target="$config/$name"
    if [[ -L $target && $(readlink -f "$target") == "$repo/$name" ]]; then
        continue
    fi
    if [[ -e $target || -L $target ]]; then
        mv "$target" "$target.bak-$stamp"
        warn "moved your old $target to $target.bak-$stamp"
    fi
    ln -s "$repo/$name" "$target"
done

# Terminal font. Google Sans Rounded, used by the rest of the desktop, is not shipped here.
fonts="$HOME/.local/share/fonts"
gfonts=https://raw.githubusercontent.com/google/fonts/main/ofl/googlesanscode
for style in "" -Italic; do
    [[ -f $fonts/GoogleSansCode$style.ttf ]] ||
        curl -fsSL --create-dirs -o "$fonts/GoogleSansCode$style.ttf" "$gfonts/GoogleSansCode$style%5Bwght%5D.ttf"
done
fc-cache -f "$fonts"
[[ -f $fonts/GoogleSansRounded.ttf ]] || say "Put GoogleSansRounded.ttf in $fonts for the desktop font"

# ---------- 3. kitty colors ----------
# matugen writes the palette to this file on every wallpaper change.
kitty_conf="$config/kitty/kitty.conf"
include="include ~/.local/state/matugen/kitty.conf"
if [[ ! -e $kitty_conf ]]; then
    say "Creating $kitty_conf"
    mkdir -p "$(dirname "$kitty_conf")"
    printf '%s\nfont_family Google Sans Code\nfont_size 10.0\nwindow_padding_width 12\n' "$include" >"$kitty_conf"
elif ! grep -qxF "$include" "$kitty_conf"; then
    say "Adding wallpaper colors to $kitty_conf"
    printf '\n%s\n' "$include" >>"$kitty_conf"
fi

# ---------- 4. wallpapers ----------
walls="$HOME/Pictures/Wallpapers"
mkdir -p "$walls"
if [[ -z $(find "$walls" -maxdepth 1 -type f -print -quit) ]]; then
    say "Copying Hyprland's default wallpapers to $walls (add your own there)"
    cp /usr/share/hypr/wall*.png "$walls/"
fi

# ---------- 5. services ----------
say "Enabling services"
sudo systemctl enable --now bluetooth.service
case $profiles in
    tlp-pd) sudo systemctl enable --now tlp-pd.service ;;
    power-profiles-daemon) sudo systemctl enable --now power-profiles-daemon.service ;;
esac
# The shell's Wi-Fi panel needs NetworkManager. Don't start a second network
# manager next to one that is already in charge: that drops the connection.
others=()
for unit in iwd systemd-networkd connman netctl dhcpcd; do
    systemctl is-enabled "$unit.service" &>/dev/null && others+=("$unit")
done
if systemctl is-enabled NetworkManager.service &>/dev/null; then
    :
elif (( ${#others[@]} == 0 )); then
    sudo systemctl enable NetworkManager.service
    warn "NetworkManager enabled; it starts on the next boot"
else
    warn "not enabling NetworkManager because ${others[*]} manages your network;"
    warn "the Wi-Fi panel needs NetworkManager (switch over yourself if you want it)"
fi

# ---------- 6. relayd ----------
# The bar's phone pill talks to relayd; without it the pill stays hidden.
relay_dir="${RELAY_DIR:-$HOME/Projects/relay}"
if [[ -f $relay_dir/daemon/relayd.service ]]; then
    say "Building relayd from $relay_dir"
    cargo install --path "$relay_dir/daemon" --root "$HOME/.local" --locked --quiet
    # A copy, not a link, so moving the repo can't break the service.
    mkdir -p "$config/systemd/user"
    cp "$relay_dir/daemon/relayd.service" "$config/systemd/user/relayd.service"
    systemctl --user daemon-reload
    systemctl --user enable relayd.service
    systemctl --user restart relayd.service 2>/dev/null || warn "relayd starts with your next graphical login"
else
    warn "Relay not found at $relay_dir; the phone pill stays hidden (set RELAY_DIR to install it)"
fi

# ---------- 7. lid lock (optional) ----------
lid=/etc/systemd/logind.conf.d/10-lid-lock.conf
if [[ ! -e $lid ]]; then
    read -rp "Lock the screen when the lid closes, instead of suspending? [y/N] " answer
    if [[ $answer == [yY]* ]]; then
        sudo install -Dm644 "$repo/logind/10-lid-lock.conf" "$lid"
        warn "lid setting applies after a reboot"
    fi
fi

say "Done. Log out and pick Hyprland or niri at your login screen (or run 'start-hyprland' / 'niri-session' from a TTY)."
cat <<EOF

    Your monitors: edit $repo/hypr/conf/monitors.lua (unknown screens get their preferred mode).
    Apps on keys: SUPER+B firefox, SUPER+E nemo, SUPER+C code; install them or change
                  $repo/hypr/conf/binds.lua.
    Profile picture: put an image at ~/.face (or pick one from the dashboard).
    Keybinds: SUPER+SHIFT+H once you're in.
EOF
