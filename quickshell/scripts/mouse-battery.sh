#!/usr/bin/env bash

CACHE="$HOME/.cache/waybar-vxe-battery"

mkdir -p "$(dirname "$CACHE")"

# Try to get the current battery percentage
battery=$(atkctl battery 2>/dev/null | grep -oE '[0-9]+%' | head -n1)

if [[ -n "$battery" ]]; then
    # Save the latest valid reading
    printf '%s' "$battery" > "$CACHE"
    status="Connected"
else
    # Reuse the last known reading
    battery=$(cat "$CACHE" 2>/dev/null)
    status="Sleeping / unavailable"
fi

if [[ -n "$battery" ]]; then
    printf '{"text":"󰍽 %s","tooltip":"VXE R1 Battery: %s (%s)","class":"normal"}\n' \
        "$battery" "$battery" "$status"
else
    printf '{"text":"󰍽 --","tooltip":"VXE R1 battery has not been detected yet","class":"unavailable"}\n'
fi

