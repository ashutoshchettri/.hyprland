pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Material 3 roles from matugen (written by hypr/scripts/wallpaper.sh).
// Falls back to the Tidepool palette until the first colors.json exists.
// matugen's on_* roles are named text* here: a QML property called onX is
// parsed as a signal handler whenever a property X also exists.
Singleton {
    id: root

    readonly property string file: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell/colors.json"
    property var scheme: ({})

    function role(name, fallback) {
        const r = scheme[name];
        return r ? r.dark.color : fallback;
    }
    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    readonly property color surface: role("surface", "#121618")
    readonly property color surfaceContainer: role("surface_container", "#1a1f22")
    readonly property color surfaceContainerHigh: role("surface_container_high", "#252c30")
    readonly property color surfaceContainerHighest: role("surface_container_highest", "#2e363a")
    readonly property color text: role("on_surface", "#d7dcd9")
    readonly property color textVariant: role("on_surface_variant", "#9aa5a6")
    readonly property color outline: role("outline", "#5d6a6e")
    readonly property color primary: role("primary", "#8fc7bb")
    readonly property color secondary: role("secondary", "#a6c8c0")
    readonly property color textOnPrimary: role("on_primary", "#1f3d38")
    readonly property color primaryContainer: role("primary_container", "#1f3d38")
    readonly property color textOnPrimaryContainer: role("on_primary_container", "#8fc7bb")
    readonly property color secondaryContainer: role("secondary_container", "#252c30")
    readonly property color textOnSecondaryContainer: role("on_secondary_container", "#d7dcd9")
    readonly property color tertiary: role("tertiary", "#d4b27a")
    readonly property color error: role("error", "#e08f8a")
    readonly property color textOnError: role("on_error", "#121618")

    FileView {
        path: root.file
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                root.scheme = JSON.parse(text()).colors;
            } catch (e) {
                console.warn(`Colors: ignoring unreadable ${root.file}: ${e}`);
            }
        }
    }
}
