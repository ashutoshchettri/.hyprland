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
    property var scheme: ({}) // from the wallpaper (colors.json)
    property var customScheme: ({}) // generated from Settings.accent by matugen

    function role(name, fallback) {
        const r = (Settings.colorSource === "custom" ? customScheme : scheme)[name];
        return r ? r[Settings.dark ? "dark" : "light"].color : fallback;
    }

    // Rebuild the custom palette a moment after the seed color or scheme type stops changing.
    function regenerate() {
        if (Settings.colorSource === "custom")
            debounce.restart();
    }
    Connections {
        target: Settings
        function onColorSourceChanged() { root.regenerate(); }
        function onAccentChanged() { root.regenerate(); }
        function onSchemeChanged() { root.regenerate(); }
        function onContrastChanged() { root.regenerate(); }
    }
    Timer {
        id: debounce
        interval: 250
        onTriggered: {
            if (!/^#[0-9a-fA-F]{6}$/.test(Settings.accent))
                return;
            gen.command = ["matugen", "color", "hex", Settings.accent, "-m", "dark", "-t", Settings.scheme, "--contrast", String(Settings.contrast), "--json", "hex", "--dry-run"];
            gen.running = true;
        }
    }
    Process {
        id: gen
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.customScheme = JSON.parse(text).colors;
                } catch (e) {
                    console.warn(`Colors: matugen gave unreadable output for ${Settings.accent}: ${e}`);
                }
            }
        }
    }
    // niri includes this file (niri/config.kdl) for the focus ring; it live-reloads when the file changes.
    // primary animates for 700 ms, so write once it settles.
    onPrimaryChanged: niriSync.restart()
    Timer {
        id: niriSync
        interval: 900
        onTriggered: niriColors.setText(`layout {\n    focus-ring { active-color "${root.primary}"; }\n}\n`)
    }
    FileView {
        id: niriColors
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell/niri-colors.kdl"
        printErrors: false
    }
    Component.onCompleted: {
        regenerate();
        niriSync.restart();
    }
    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    // Pure black panels; High and Highest are dark grays so hover, selection and cards stay visible.
    property color surface: "#000000"
    property color surfaceContainer: "#000000"
    property color surfaceContainerHigh: "#1a1a1a" // hover, selection and cards: must differ from the black panels
    property color surfaceContainerHighest: "#262626"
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
