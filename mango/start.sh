#!/bin/sh
# Session entry for mango: pick the render GPU, then start it (the counterpart of niri/render-gpu.sh).
# wlroots renders on the first card of WLR_DRM_DEVICES and copies to the others.
# External monitor on the NVIDIA card (DP/HDMI connector) -> NVIDIA first, so no Intel->NVIDIA copy.
# Otherwise Intel first and the NVIDIA card can stay asleep.
intel=$(readlink -f /dev/dri/by-path/pci-0000:00:02.0-card)
nvidia=$(readlink -f /dev/dri/by-path/pci-0000:01:00.0-card)
first=$intel second=$nvidia
for s in /sys/class/drm/card*-DP-*/status /sys/class/drm/card*-HDMI-*/status; do
    [ "$(cat "$s" 2>/dev/null)" = connected ] && first=$nvidia second=$intel
done
export WLR_DRM_DEVICES="$first:$second"
exec mango -c "$HOME/.config/mango/config.conf"
