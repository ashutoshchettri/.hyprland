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

    property color surface: role("surface", "#121618")
    property color surfaceContainer: role("surface_container", "#1a1f22")
    property color surfaceContainerHigh: role("surface_container_high", "#252c30")
    property color surfaceContainerHighest: role("surface_container_highest", "#2e363a")
    property color text: role("on_surface", "#d7dcd9")
    property color textVariant: role("on_surface_variant", "#9aa5a6")
    property color outline: role("outline", "#5d6a6e")
    property color primary: role("primary", "#8fc7bb")
    property color secondary: role("secondary", "#a6c8c0")
    property color textOnPrimary: role("on_primary", "#1f3d38")
    property color primaryContainer: role("primary_container", "#1f3d38")
    property color textOnPrimaryContainer: role("on_primary_container", "#8fc7bb")
    property color secondaryContainer: role("secondary_container", "#252c30")
    property color textOnSecondaryContainer: role("on_secondary_container", "#d7dcd9")
    property color tertiary: role("tertiary", "#d4b27a")
    property color error: role("error", "#e08f8a")
    property color textOnError: role("on_error", "#121618")

    // Wallpaper change: crossfade every role so the whole shell recolors smoothly instead of snapping.
    Behavior on surface { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on surfaceContainer { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on surfaceContainerHigh { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on surfaceContainerHighest { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on text { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on textVariant { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on outline { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on primary { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on secondary { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on textOnPrimary { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on primaryContainer { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on textOnPrimaryContainer { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on secondaryContainer { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on textOnSecondaryContainer { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on tertiary { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on error { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }
    Behavior on textOnError { ColorAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.standard } }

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
