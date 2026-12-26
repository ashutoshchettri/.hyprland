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

    // Called on another monitor, mango moves it there but centers it: hang it from the bar again.
    readonly property var centered: Mango.windows.find(w => {
        const s = Quickshell.screens.find(s => s.name === w.monitor);
        return w.appid === appId && w.is_visible && s && Math.abs(w.x + w.width / 2 - s.x - s.width / 2) <= 1;
    }) ?? null
    onCenteredChanged: {
        if (!centered)
            return;
        const s = Quickshell.screens.find(s => s.name === centered.monitor);
        Mango.dispatch(`movewin,${s.x + s.width - centered.width},${s.y + Style.barStrip - 1} client,${centered.id}`);
    }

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
