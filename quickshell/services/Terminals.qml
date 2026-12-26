pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// The two dropdown terminals: scratchpads of the compositor (mango/conf/rules.conf, pypr/config.toml), SUPER+A
// toggles the first. Hiding one only minimizes it: its programs run until it is closed.
Singleton {
    id: root

    readonly property bool available: !Niri.active // niri has no scratchpads
    readonly property var appIds: [Mango.active ? "dropdown" : "foot-dropterm", "dropterm2"]
    readonly property var pyprNames: ["term", "term2"]
    readonly property var windows: appIds.map(id => ToplevelManager.toplevels.values.find(t => t.appId === id) ?? null) // null: not running
    readonly property bool running: windows.some(w => w)
    readonly property int shown: appIds.findIndex(id => Mango.active ? Mango.windows.some(w => w.appid === id && w.is_visible) : Hyprland.toplevels.values.some(t => t.wayland?.appId === id && t.workspace && !t.workspace.name.startsWith("special"))) // -1: none
    property int last: 0 // the one a click on the bar brings back

    function toggle(i) {
        last = i;
        if (Mango.active)
            Mango.dispatch(`toggle_named_scratchpad,${appIds[i]},none,foot --app-id ${appIds[i]}`);
        else
            Quickshell.execDetached(["pypr", "toggle", pyprNames[i]]);
    }
    // Minimizes the terminal on screen, else brings one back, else starts the first.
    function toggleLast() {
        toggle(shown >= 0 ? shown : windows[last] ? last : Math.max(0, windows.findIndex(w => w)));
    }
}
