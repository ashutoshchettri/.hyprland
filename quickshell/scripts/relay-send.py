#!/usr/bin/env python3
"""relay-send.py: pick files with the desktop file chooser (xdg-desktop-portal)
and send them to the phone with `elara-link send`."""

import subprocess
import sys
from urllib.parse import unquote, urlparse

import gi

gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib  # noqa: E402


def pick_files() -> list[str]:
    bus = Gio.bus_get_sync(Gio.BusType.SESSION)
    loop = GLib.MainLoop()
    token = f"relay_send_{GLib.random_int()}"
    sender = bus.get_unique_name()[1:].replace(".", "_")
    handle = f"/org/freedesktop/portal/desktop/request/{sender}/{token}"
    uris: list[str] = []

    def on_response(_conn, _sender, _path, _iface, _signal, params):
        code, results = params.unpack()
        if code == 0:  # 1 = cancelled, 2 = failed
            uris.extend(results.get("uris", []))
        loop.quit()

    # Subscribe before the call so the response can't be missed.
    bus.signal_subscribe("org.freedesktop.portal.Desktop", "org.freedesktop.portal.Request",
                         "Response", handle, None, Gio.DBusSignalFlags.NONE, on_response)
    bus.call_sync("org.freedesktop.portal.Desktop", "/org/freedesktop/portal/desktop",
                  "org.freedesktop.portal.FileChooser", "OpenFile",
                  GLib.Variant("(ssa{sv})", ("", "Send to phone", {
                      "multiple": GLib.Variant("b", True),
                      "handle_token": GLib.Variant("s", token),
                  })),
                  None, Gio.DBusCallFlags.NONE, -1, None)
    loop.run()
    return [unquote(urlparse(u).path) for u in uris if u.startswith("file://")]


def main() -> int:
    files = pick_files()
    if not files:
        return 0
    sent = subprocess.run(["elara-link", "send", *files], capture_output=True, text=True, check=False)
    if sent.returncode != 0:
        # relayd's own notifications cover success; say why it failed.
        subprocess.run(["notify-send", "-a", "Elara Link", "Couldn't send to the phone",
                        sent.stderr.strip().removeprefix("relay: ")], check=False)
    return sent.returncode


if __name__ == "__main__":
    sys.exit(main())
