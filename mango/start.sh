#!/bin/sh
# Session entry for mango: render on Intel, copy to NVIDIA for the external monitor.
# wlroots renders on the first card of WLR_DRM_DEVICES and copies to the others.
# NVIDIA-first (when an external monitor is connected) hung the session on driver 620.85.02.
intel=$(readlink -f /dev/dri/by-path/pci-0000:00:02.0-card)
nvidia=$(readlink -f /dev/dri/by-path/pci-0000:01:00.0-card)
export WLR_DRM_DEVICES="$intel:$nvidia"
# Draw the cursor in software: the hardware cursor plane stutters here.
export WLR_NO_HARDWARE_CURSORS=1
exec mango -c "$HOME/.config/mango/config.conf"
