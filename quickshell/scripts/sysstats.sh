#!/bin/sh
# One sample for the system monitor; each line is "<key> <values...>".
# Read by services/SysStats.qml every 2 s while the panel is open.
grep '^cpu' /proc/stat
grep -E '^(MemTotal|MemAvailable|SwapTotal|SwapFree):' /proc/meminfo | tr -d ':'
for h in /sys/class/hwmon/hwmon*; do
    [ "$(cat "$h/name")" = coretemp ] && echo "temp $(cat "$h/temp1_input")" && break
done
echo "disk $(df -B1 --output=used,size / | tail -1)"
awk -F'[: ]+' 'NR > 2 && $2 != "lo" { rx += $3; tx += $11 } END { print "net", rx, tx }' /proc/net/dev
echo "up $(cut -d' ' -f1 /proc/uptime)"
# Per-process CPU time (utime+stime, clock ticks) and RSS (pages); SysStats
# turns the change between samples into live %CPU, like top.
echo "hz $(getconf CLK_TCK) $(getconf PAGESIZE)"
for f in /proc/[0-9]*/stat; do
    read -r line < "$f" 2>/dev/null || continue
    pid=${line%% *}
    comm=${line#*(}; comm=${comm%)*}
    read -ra rest <<< "${line##*) }"
    # rest[0] is field 3 (state): utime = field 14, stime = 15, rss = 24
    echo "p $pid $(( rest[11] + rest[12] )) ${rest[21]} $comm"
done
