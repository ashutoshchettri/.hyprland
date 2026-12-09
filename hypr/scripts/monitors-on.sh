#!/bin/bash
# monitors-on.sh: wake the screens, on whichever compositor is running.
# Used by hypridle's after_sleep_cmd.

if [[ -n $NIRI_SOCKET ]]; then
    niri msg action power-on-monitors
else
    hyprctl dispatch 'hl.dsp.dpms({action = "on"})'
fi
