#!/bin/bash



case $1 in
    c) cliphist list | rofi -dmenu -i -no-show-icons -p "Clipboard" -theme-str 'window {width: 600px;}' | cliphist decode | wl-copy
        ;;
    w)  if [ "$(echo -e "Yes\nNo" | rofi -dmenu -no-show-icons -p "Clear clipboard history?" -theme-str 'listview {lines: 2;}')" == "Yes" ] ; then
            cliphist wipe
        fi
        ;;
    l)  cliphist list | wc -l
        ;;
    *)  echo -e "cliphist.sh [action]"
        echo "c :  cliphist list and copy selected"
        echo "d :  cliphist list and delete selected"
        echo "w :  cliphist wipe database"
        echo "l :  show the number of items in the clipboard"
        exit 1
        ;;
esac
