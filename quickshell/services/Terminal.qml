pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// The dropdown terminal: a scratchpad of the compositor (mango/conf/rules.conf, pypr/config.toml), also on SUPER+A.
// Hiding it only minimizes it: its programs run until it is closed.
Singleton {
    id: root

    readonly property bool available: !Niri.active // niri has no scratchpads
    readonly property string appId: Mango.active ? "dropdown" : "foot-dropterm"
    readonly property var window: ToplevelManager.toplevels.values.find(t => t.appId === appId) ?? null
    readonly property bool running: window !== null
    readonly property bool shown: Mango.active ? Mango.windows.some(w => w.appid === appId && w.is_visible) : Hyprland.toplevels.values.some(t => t.wayland?.appId === appId && t.workspace && !t.workspace.name.startsWith("special"))

    function toggle() {
        if (Mango.active)
            Mango.dispatch(`toggle_named_scratchpad,${appId},none,foot --app-id ${appId}`);
        else
            Quickshell.execDetached(["pypr", "toggle", "term"]);
    }
    function close() {
        window?.close();
    }
}
