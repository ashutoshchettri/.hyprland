#!/bin/sh
# Run by niri.service before niri starts: pick the render GPU for this session.
# External monitor on the NVIDIA card (DP/HDMI connector) -> NVIDIA renders, so no Intel->NVIDIA copy.
# Otherwise Intel renders and the NVIDIA card can stay asleep. Always writes render.kdl: config.kdl includes it.
dir=$(dirname "$(readlink -f "$0")")
dev=pci-0000:00:02.0-render
for s in /sys/class/drm/card*-DP-*/status /sys/class/drm/card*-HDMI-*/status; do
    [ "$(cat "$s" 2>/dev/null)" = connected ] && dev=pci-0000:01:00.0-render
done
printf 'debug { render-drm-device "/dev/dri/by-path/%s"; }\n' "$dev" > "$dir/render.kdl"
