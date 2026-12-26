#!/usr/bin/env python3
"""One set of workspaces shared by both monitors, as in Hyprland and niri.

mango gives every monitor its own tags. Here each tag number has one home: odd ones the laptop, even ones the
external monitor (the same split as niri/conf/workspaces.kdl). binds.conf and the bar's Workspaces.qml send each
number to its home; mango falls back to the current monitor while the home is not connected.

  watch   when the second monitor connects, move the windows that sit on the wrong one
  send N  move the focused window to workspace N without following it
"""
import json
import subprocess
import sys
import time

LAPTOP = "eDP-1"
EXTERNAL = "DP-1"


def home(tag):
    return LAPTOP if tag % 2 else EXTERNAL


def get(what):
    return json.loads(subprocess.run(["mmsg", "get", what], capture_output=True, text=True, check=True).stdout)


def dispatch(command):
    subprocess.run(["mmsg", "dispatch", command], stdout=subprocess.DEVNULL, check=True)


def views():
    """The tag each monitor shows, and the focused monitor."""
    monitors = get("all-monitors")["monitors"]
    shown = {m["name"]: next((t["index"] for t in m["tags"] if t["is_active"]), 1) for m in monitors}
    return shown, next((m["name"] for m in monitors if m["active"]), LAPTOP)


def show(shown, focused):
    # Viewing a tag also focuses its monitor, so the focused one goes last.
    for name in sorted(shown, key=lambda n: n == focused):
        dispatch(f"viewcrossmon,{shown[name]},{name}")


def arrange():
    shown, focused = views()
    current = shown[focused]
    for w in get("all-clients")["clients"]:
        # Minimized windows have no tag; the dropdown terminal shows up wherever it is called.
        if w["tags"] and not w["is_namedscratchpad"] and w["monitor"] != home(w["tags"][0]):
            dispatch(f"tagmon,{home(w['tags'][0])},1 client,{w['id']}")
    for name, first in ((LAPTOP, 1), (EXTERNAL, 2)):
        if home(shown[name]) != name:
            shown[name] = first
    shown[home(current)] = current
    show(shown, home(current))


def watch():
    before = set()
    with subprocess.Popen(["mmsg", "watch", "all-monitors"], stdout=subprocess.PIPE, text=True) as events:
        for line in events.stdout:
            names = {m["name"] for m in json.loads(line)["monitors"]}
            if names != before and {LAPTOP, EXTERNAL} <= names:
                time.sleep(0.3)  # mango is still placing the new monitor
                arrange()
            before = names


def send(tag):
    shown, focused = views()
    if home(tag) == focused or home(tag) not in shown:
        dispatch(f"tagsilent,{tag}")
        return
    dispatch(f"tagcrossmon,{tag},{home(tag)}")
    show(shown, focused)


if sys.argv[1:] == ["watch"]:
    watch()
elif len(sys.argv) == 3 and sys.argv[1] == "send":
    send(int(sys.argv[2]))
else:
    sys.exit(__doc__)
