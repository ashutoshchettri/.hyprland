#!/bin/sh
# One sample for the system monitor; each line is "<key> <values...>".
# Read by services/SysStats.qml every 2 s while the panel is open.
head -1 /proc/stat
grep -E '^(MemTotal|MemAvailable|SwapTotal|SwapFree):' /proc/meminfo | tr -d ':'
for h in /sys/class/hwmon/hwmon*; do
    [ "$(cat "$h/name")" = coretemp ] && echo "temp $(cat "$h/temp1_input")" && break
done
echo "disk $(df -B1 --output=used,size / | tail -1)"
awk -F'[: ]+' 'NR > 2 && $2 != "lo" { rx += $3; tx += $11 } END { print "net", rx, tx }' /proc/net/dev
echo "up $(cut -d' ' -f1 /proc/uptime)"
# %CPU is averaged over each process's lifetime (cheap; no second sample needed).
ps -eo pcpu=,pmem=,comm= --sort=-pcpu | grep -vE ' (ps|sh|grep|head|sed|sysstats.sh)$' | head -5 | sed 's/^/proc /'
