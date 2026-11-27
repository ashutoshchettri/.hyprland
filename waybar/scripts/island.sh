#!/bin/bash
# island.sh — waybar "dynamic island" (center module).
#
#   island.sh            run an island; waybar starts one per bar and reads one JSON line per state
#   island.sh push EVT   send EVT (e.g. "bright") to every running island; used by brightness keys
#
# Default state is the clock. Now-playing media replaces it while a player is playing.
# Volume/brightness changes and new notifications take over briefly, then it falls back.

runtime="${XDG_RUNTIME_DIR:-/tmp}"

if [[ "$1" == push ]]; then
    for f in "$runtime"/waybar-island.*.fifo; do
        # timeout: a stale fifo with no reader must never hang a keybind
        [[ -p "$f" ]] && timeout 0.3 bash -c 'printf "%s\n" "$1" > "$2"' _ "$2" "$f"
    done
    exit 0
fi

LEVEL_MS=1500
NOTIF_MS=3000

# One fifo per island: with two monitors waybar runs two islands, and each must see every event.
fifo="$runtime/waybar-island.$$.fifo"
rm -f "$fifo" && mkfifo "$fifo" || exit 1
exec 3<>"$fifo"

# Each producer runs as its own session (setsid), so cleanup can kill the whole pipeline as a group.
pids=()
produce() { setsid bash -c "$1" >"$fifo" 2>/dev/null & pids+=($!); }
cleanup() {
    local p
    for p in "${pids[@]}"; do kill -- "-$p" 2>/dev/null; done
    rm -f "$fifo"
}
trap cleanup EXIT
trap 'exit 0' TERM INT HUP

# --- producers: each writes tab-separated "kind<TAB>fields" lines into the fifo ---

# Media: one line per status/track change of the active player; an empty line when it disappears.
produce "playerctl --follow metadata --format $'media\t{{status}}\t{{artist}}\t{{title}}'"

# Volume: any change on an output sink. Duplicate events are filtered in the main loop.
produce "pactl subscribe | grep --line-buffered -F \"'change' on sink #\" | sed -u 's/.*/vol/'"

# Notifications: read-only watch of Notify calls on the session bus (args: app, replaces_id, icon, summary, ...).
produce "dbus-monitor --session \"type='method_call',interface='org.freedesktop.Notifications',member='Notify'\" | awk '
    /member=Notify/ { on = 1; n = 0; next }
    on && /^   string \"/ {
        s = \$0; sub(/^   string \"/, \"\", s); sub(/\"\$/, \"\", s); gsub(/\t/, \" \", s)
        v[n++] = s
        if (n == 3) { printf \"notif\t%s\t%s\n\", v[0], v[2]; fflush(); on = 0 }
    }'"

# Clock: tick on every minute boundary.
produce 'while :; do echo tick; sleep $((60 - 10#$(date +%S))); done'

# --- rendering ---

now_ms() { echo $(( ${EPOCHREALTIME/./} / 1000 )); }
# Pango markup escaping. "\&" because bash 5.2+ treats a bare & in the replacement as the matched text.
esc() { local s=${1//&/\&amp;}; s=${s//</\&lt;}; printf '%s' "${s//>/\&gt;}"; }
trunc() { if (( ${#1} > $2 )); then printf '%s…' "${1:0:$2-1}"; else printf '%s' "$1"; fi; }
last_out=""
emit() {
    local out
    out=$(jq -cn --arg text "$1" --arg class "$2" --arg tooltip "$3" '{text: $text, class: $class, tooltip: $tooltip}')
    [[ "$out" == "$last_out" ]] || { printf '%s\n' "$out"; last_out=$out; }
}

bar() {
    local n=$(( ($1 + 5) / 10 )) out="" i
    (( n > 10 )) && n=10
    for ((i = 0; i < 10; i++)); do (( i < n )) && out+="▰" || out+="▱"; done
    printf '%s' "$out"
}

volume() {  # prints "<percent> <muted 0|1>"
    wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null \
        | awk '{ printf "%d %d\n", $2 * 100 + 0.5, /MUTED/ ? 1 : 0 }'
}

m_status="" m_artist="" m_title=""

render_base() {
    local clock date
    clock=$(date '+%a %d · %I:%M %p')
    date=$(date '+%A, %d %B %Y')
    if [[ "$m_status" == Playing ]]; then
        local track="${m_title:-$m_artist}"
        [[ -n "$m_title" && -n "$m_artist" ]] && track+=" — $m_artist"
        emit "󰝚  $(esc "$(trunc "$track" 40)")  ·  $(date '+%I:%M %p')" media "$(esc "$track")"
    else
        emit "$clock" idle "$date"
    fi
}

# --- main loop ---

read -r last_vol last_mute < <(volume)
until=0   # end of the current transient state (ms epoch); 0 = none
render_base

while :; do
    if (( until )); then
        left=$(( until - $(now_ms) ))
        if (( left <= 0 )); then until=0; render_base; continue; fi
        IFS=$'\t' read -r -u 3 -t "$(printf '%d.%03d' $((left / 1000)) $((left % 1000)))" kind a b c
    else
        IFS=$'\t' read -r -u 3 kind a b c
    fi
    (( $? > 128 )) && continue   # timed out: top of loop ends the transient

    case "$kind" in
        media)
            m_status=$a m_artist=$b m_title=$c
            (( until )) || render_base
            ;;
        "")   # player closed
            m_status=""
            (( until )) || render_base
            ;;
        tick)
            (( until )) || render_base
            ;;
        vol)
            read -r v m < <(volume)
            [[ "$v" == "$last_vol" && "$m" == "$last_mute" ]] && continue
            last_vol=$v last_mute=$m
            if (( m )); then emit "󰖁  $(bar 0)  muted" level "Volume muted"
            else emit "󰕾  $(bar "$v")  $v%" level "Volume $v%"; fi
            until=$(( $(now_ms) + LEVEL_MS ))
            ;;
        bright)
            p=$(brightnessctl -m 2>/dev/null | cut -d, -f4); p=${p%\%}
            emit "󰃠  $(bar "$p")  $p%" level "Brightness $p%"
            until=$(( $(now_ms) + LEVEL_MS ))
            ;;
        notif)
            [[ "$(swaync-client -D 2>/dev/null)" == true ]] && continue   # Do Not Disturb
            text="$a"; [[ -n "$b" ]] && text+=" · $b"
            emit "󰂚  $(esc "$(trunc "$text" 45)")" notif "$(esc "$text")"
            until=$(( $(now_ms) + NOTIF_MS ))
            ;;
    esac
done
