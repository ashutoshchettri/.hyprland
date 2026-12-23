#!/bin/bash
# monitors-on.sh: wake the screens, on whichever compositor is running.
# Used by hypridle's after_sleep_cmd.

if [[ -n $NIRI_SOCKET ]]; then
    niri msg action power-on-monitors
elif [[ -n $MANGO_INSTANCE_SIGNATURE ]]; then
    for m in $(mmsg get all-monitors | jq -r '.monitors[].name'); do mmsg dispatch "wakeup_monitor,$m"; done
else
    hyprctl dispatch 'hl.dsp.dpms({action = "on"})'
fi
