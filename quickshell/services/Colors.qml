pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.components

// Elara's palette (~/Projects/Zenith-Space/DESIGN.md): Material 3 tonal spot from
// the brand purple #7C4DFF, never the wallpaper. Regenerate, do not hand-pick.
// The dark surfaces, text and accents are Caelestia's (Catppuccin Mocha, tonal spot), to match its bar.
// The on_* roles are named text* here: a QML property called onX is parsed as a
// signal handler whenever a property X also exists.
Singleton {
    id: root

    function pick(light, dark) {
        return Settings.dark ? dark : light;
    }

    // Palette files for the rest of the desktop, rewritten when the palette changes:
    // GTK 3/4 (@define-color, imported by gtk.css) and Qt (qt6ct color scheme).
    // The colors animate for 700 ms, so write once they settle.
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell"
    onPrimaryChanged: themeSync.restart()
    onTextChanged: themeSync.restart()
    onErrorChanged: themeSync.restart()
    Timer {
        id: themeSync
        interval: 900
        onTriggered: {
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
        id: gtkColors
        path: root.stateDir + "/gtk-colors.css"
        printErrors: false
    }
    FileView {
        id: qtColors
        path: root.stateDir + "/qt-colors.conf"
        printErrors: false
    }
    Component.onCompleted: themeSync.restart()
    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    property color surface: pick("#fdf7ff", "#131317")
    property color surfaceContainerLowest: pick("#ffffff", "#0e0e12")
    property color surfaceContainer: pick("#f2ecf4", "#201f23")
    property color surfaceContainerHigh: pick("#ece6ee", "#2a292e")
    property color surfaceContainerHighest: pick("#e6e1e9", "#353438")
    property color text: pick("#1c1b20", "#e5e1e7")
    property color textVariant: pick("#48454e", "#c8c5d1")
    property color outline: pick("#79757f", "#918f9a")
    property color outlineVariant: pick("#cac4cf", "#47464f")
    property color primary: pick("#63568f", "#c2c1ff")
    property color secondary: pick("#615b71", "#c6c4e0")
    property color textOnPrimary: pick("#ffffff", "#2a2a60")
    property color primaryContainer: pick("#e8deff", "#4b3e76")
    property color textOnPrimaryContainer: pick("#4b3e76", "#e8deff")
    property color secondaryContainer: pick("#e7def8", "#494458")
    property color textOnSecondaryContainer: pick("#494458", "#e7def8")
    property color tertiary: pick("#7d5261", "#f5b2e0")
    property color textOnTertiary: pick("#ffffff", "#4e1e44")
    property color tertiaryContainer: pick("#ffd9e4", "#633b4a")
    property color error: pick("#ba1a1a", "#ffb4ab")
    property color alert: pick("#ba1a1a", "#93000a") // a solid red fill: error is pale in dark mode
    property color textOnError: pick("#ffffff", "#690005")

    // Dark/light switch: crossfade instead of snapping.
    Behavior on surface { CAnim { duration: Style.anim } }
    Behavior on surfaceContainerLowest { CAnim { duration: Style.anim } }
    Behavior on surfaceContainer { CAnim { duration: Style.anim } }
    Behavior on surfaceContainerHigh { CAnim { duration: Style.anim } }
    Behavior on surfaceContainerHighest { CAnim { duration: Style.anim } }
    Behavior on text { CAnim { duration: Style.anim } }
    Behavior on textVariant { CAnim { duration: Style.anim } }
    Behavior on outline { CAnim { duration: Style.anim } }
    Behavior on outlineVariant { CAnim { duration: Style.anim } }
    Behavior on primary { CAnim { duration: Style.anim } }
    Behavior on secondary { CAnim { duration: Style.anim } }
    Behavior on textOnPrimary { CAnim { duration: Style.anim } }
    Behavior on primaryContainer { CAnim { duration: Style.anim } }
    Behavior on textOnPrimaryContainer { CAnim { duration: Style.anim } }
    Behavior on secondaryContainer { CAnim { duration: Style.anim } }
    Behavior on textOnSecondaryContainer { CAnim { duration: Style.anim } }
    Behavior on tertiary { CAnim { duration: Style.anim } }
    Behavior on textOnTertiary { CAnim { duration: Style.anim } }
    Behavior on tertiaryContainer { CAnim { duration: Style.anim } }
    Behavior on error { CAnim { duration: Style.anim } }
    Behavior on textOnError { CAnim { duration: Style.anim } }
}
