pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Active keyboard layout of the main keyboard, refreshed on Hyprland's
// activelayout event. Layouts come from kb_layout in hypr/conf/input.lua.
Singleton {
    id: root

    property string layout: "" // e.g. "English (US)"
    property int count: 1 // layouts configured
    readonly property string short: layout ? layout.split(/[\s(]/)[0].slice(0, 2).toUpperCase() : "--"

    function next() {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"]);
    }

    Component.onCompleted: query.running = true

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activelayout")
                query.running = true;
        }
    }
    Process {
        id: query
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const kbs = JSON.parse(text).keyboards;
                    const kb = kbs.find(k => k.main) ?? kbs[0];
                    root.layout = kb?.active_keymap ?? "";
                    root.count = (kb?.layout ?? "").split(",").filter(s => s).length || 1;
                } catch (e) {
                    root.layout = "";
                }
            }
        }
    }
}
