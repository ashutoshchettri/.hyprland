#!/bin/sh
# ws.sh view|tag|silent N: workspace N is tag N on its monitor. Odd on the laptop (eDP-1), even on the
# external one (DP-1); with no external monitor connected everything stays on the laptop.
action=$1 n=$2
mon=eDP-1
[ $((n % 2)) -eq 0 ] && mmsg get monitor DP-1 >/dev/null 2>&1 && mon=DP-1
case $action in
view) mmsg dispatch "focusmon,$mon" && mmsg dispatch "view,$n" ;;
tag) mmsg dispatch "tagcrossmon,$n,$mon" && mmsg dispatch "focusmon,$mon" && mmsg dispatch "view,$n" ;;
silent) mmsg dispatch "tagcrossmon,$n,$mon" ;;
esac
