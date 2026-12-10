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
    // Palette files for the rest of the desktop, rewritten when the palette changes:
    // niri (focus ring, included by niri/config.kdl, live-reloads), GTK 3/4 (@define-color, imported by
    // gtk.css) and Qt (qt6ct color scheme). The colors animate for 700 ms, so write once they settle.
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell"
    onPrimaryChanged: themeSync.restart()
    onTextChanged: themeSync.restart()
    onErrorChanged: themeSync.restart()
    Timer {
        id: themeSync
        interval: 900
        onTriggered: {
            niriColors.setText(`layout {\n    focus-ring { active-color "${root.primary}"; }\n}\n`);
            const gtk = {
                accent_color: primary, accent_bg_color: primary, accent_fg_color: textOnPrimary,
                window_bg_color: surface, window_fg_color: text,
                view_bg_color: surface, view_fg_color: text,
                headerbar_bg_color: surface, headerbar_fg_color: text,
                dialog_bg_color: surface, dialog_fg_color: text,
                popover_bg_color: surfaceContainerHigh, popover_fg_color: text,
                card_bg_color: surfaceContainerHigh, card_fg_color: text,
                sidebar_bg_color: surface, sidebar_fg_color: text,
                destructive_bg_color: error, destructive_fg_color: textOnError
            };
            gtkColors.setText(Object.keys(gtk).map(k => `@define-color ${k} ${gtk[k]};\n`).join(""));
            // QPalette order: WindowText Button Light Midlight Dark Mid Text BrightText ButtonText Base Window
            // Shadow Highlight HighlightedText Link LinkVisited AlternateBase ToolTipBase ToolTipText PlaceholderText Accent
            const qt = [text, surfaceContainerHigh, surfaceContainerHighest, surfaceContainerHigh, surface, surfaceContainerHigh, text, text, text, surface, surface,
                surface, primary, textOnPrimary, primary, textVariant, surfaceContainerHigh, surfaceContainerHigh, text, textVariant, primary].join(", ");
            qtColors.setText(`[ColorScheme]\nactive_colors=${qt}\ninactive_colors=${qt}\ndisabled_colors=${qt.replace(new RegExp(String(text), "g"), String(textVariant))}\n`);
        }
    }
    FileView {
        id: niriColors
        path: root.stateDir + "/niri-colors.kdl"
        printErrors: false
    }
    FileView {
        id: gtkColors
        path: root.stateDir + "/gtk-colors.css"
        printErrors: false
    }
    FileView {
        id: qtColors
        path: root.stateDir + "/qt-colors.conf"
        printErrors: false
    }
    Component.onCompleted: {
        regenerate();
        themeSync.restart();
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
