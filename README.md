# dotfiles

Hyprland desktop with a hand-built [Quickshell](https://quickshell.org) shell: Elara Shell, a frame around the screen with the bar as its top edge, panels that grow out of it, launcher, notifications, OSD, lock screen and polkit prompts, all in the Elara suite's colors (terminal and fallback lock screen through [matugen](https://github.com/InioX/matugen)). Inspired by [Caelestia](https://github.com/caelestia-dots/shell). Replaces waybar, rofi, swaync, hyprlock and a separate polkit agent.

![Dashboard](docs/screenshots/dashboard.jpg)

## Features

- **Bar**: one pill per item: workspaces, tray, clock island with a music visualizer, network, Bluetooth, volume, mic, brightness, battery, control center and power. Pills change color for state (unread notifications, Bluetooth connected, recording).
- **Panels**: each bar item opens its own panel: dashboard, notifications, control center, Wi-Fi list, Bluetooth devices, power menu and system monitor; a clipboard button opens clipboard history. They open with Material 3 motion.
- **Dashboard**: large clock, date and weather beside a month calendar. While music plays, a strip with the blurred album art, visualizer, seekable progress bar and controls appears along the bottom; with nothing playing it is gone.
- **Control center**: toggles for Wi-Fi, Bluetooth, silent mode, mic, night light, screen recording, keep awake and visualizer. Power profiles, volume with output switching and per-app volume, and brightness.
- **Launcher**: app icon grid and a wallpaper carousel; open windows, clipboard history, emoji and keybind help each open on their own key.
- **Lock screen**: large clock, weather, now playing with controls and visualizer, password through PAM.
- **Login screen** (SDDM): the Tidepool theme in `sddm/`, styled like the lock screen. Install with `sddm/install.sh`; run it again after changing the wallpaper or `~/.face`.
- **Theming**: Elara's palette from the brand purple, dark or light, for the shell, GTK and Qt apps, the terminal (kitty) and the fallback lock screen. The wallpaper does not change colors.
- **Also**: notification popups with inline reply, volume and brightness OSD, polkit dialog, screenshot and edit menus, workspace overview, battery warnings.

## Screenshots

| | |
|---|---|
| ![Lock screen](docs/screenshots/lock.jpg) | ![Control center](docs/screenshots/control.jpg) |
| Lock screen | Control center |
| ![Launcher](docs/screenshots/launcher.jpg) | ![Wallpaper picker](docs/screenshots/wallpapers.jpg) |
| Launcher | Wallpaper picker |
| ![System monitor](docs/screenshots/sysmon.jpg) | ![Bar](docs/screenshots/desktop.jpg) |
| System monitor | Bar |
| ![Notifications](docs/screenshots/notifications.jpg) | ![Power menu](docs/screenshots/power.jpg) |
| Notifications | Power menu |

## Install (Arch Linux)

```sh
git clone https://github.com/ashutoshchettri/.hyprland ~/dotfiles
~/dotfiles/install.sh
```

The installer:

1. Installs the packages the configs use with pacman. With `paru` or `yay` it also installs `pyprland` and `grimblast-git` from the AUR.
2. Links `hypr`, `niri`, `quickshell`, `matugen` and `pypr` into `~/.config`. Existing folders are renamed to `<name>.bak-<date>`, never deleted.
3. Makes kitty load the Elara colors.
4. Copies starter wallpapers into `~/Pictures/Wallpapers` if it is empty.
5. Enables Bluetooth and the power-profile daemon. NetworkManager is enabled only when no other network manager is in use.
6. Asks whether closing the lid should lock instead of suspend.

Running it again skips finished steps. Afterwards, log out and pick Hyprland or niri at the login screen. The shell detects which one is running.

## After installing

- **Monitors**: set yours in `hypr/conf/monitors.lua`. Unknown screens get their preferred mode.
- **Apps**: `SUPER+B` opens firefox, `SUPER+E` nemo and `SUPER+C` code. Install them or change `hypr/conf/binds.lua`.
- **Wallpapers**: put images in `~/Pictures/Wallpapers` and pick one with `SUPER+SHIFT+W`.
- **Profile picture** (lock screen): put an image at `~/.face`, or pick one with `qs ipc call launcher avatar`.

## Keybinds

| Keys | Action |
|---|---|
| `SUPER+Return` | Terminal |
| `SUPER+D` | App launcher |
| `SUPER+Tab` | Window switcher |
| `SUPER+ALT+C` | Clipboard history |
| `SUPER+SHIFT+D` | Emoji picker |
| `SUPER+SHIFT+W` / `SUPER+W` | Pick wallpaper / random wallpaper |
| `SUPER+X` | Power menu |
| `SUPER+SHIFT+L` | Lock screen |
| `Print` | Screenshot |
| `SUPER+CTRL+E` | Edit dotfiles |
| `SUPER+Q` | Close window |
| `SUPER+V` / `SUPER+F` | Floating / fullscreen |
| `SUPER+1…0` | Workspaces |
| `CTRL+Escape` | Restart the shell |
| `SUPER+SHIFT+H` | All keybinds |

## Layout

```
hypr/         Hyprland config (Lua), hypridle, scripts (wallpaper, screenshot, ...)
niri/         niri config (same keys and look as hypr/; no pypr binds)
quickshell/   the shell: modules/ (bar, panels, launcher, lock, ...), services/, components/
matugen/      color templates rendered from Elara's brand color
pypr/         pyprland: dropdown terminal, zoom, minimize
logind/       optional: lock on lid close
udev/         optional, machine specific: MSI fan and power-profile rules (not installed)
install.sh    Arch Linux installer
```
