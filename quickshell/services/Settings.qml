pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Toggles that survive shell restarts, stored in
// ~/.local/state/quickshell/settings.json. Services start from these values
// and write back on change (NightLight, Idle, Notifs).
Singleton {
    property alias nightLight: adapter.nightLight
    property alias nightTemp: adapter.nightTemp
    property alias keepAwake: adapter.keepAwake
    property alias dnd: adapter.dnd
    property alias recentApps: adapter.recentApps // desktop entry ids, newest first (launcher)

    // Appearance, edited in Settings and read by Style and Colors.
    property alias fontFamily: adapter.fontFamily
    property alias fontScale: adapter.fontScale
    property alias colorSource: adapter.colorSource // wallpaper | custom
    property alias accent: adapter.accent // seed color for the custom palette
    property alias scheme: adapter.scheme // matugen scheme type for the custom palette
    property alias dark: adapter.dark
    property alias contrast: adapter.contrast // -1..1, custom palette only
    property alias radiusScale: adapter.radiusScale
    property alias barHeight: adapter.barHeight
    property alias barMargin: adapter.barMargin
    property alias barGap: adapter.barGap
    property alias showTray: adapter.showTray
    property alias panelAlpha: adapter.panelAlpha
    property alias animScale: adapter.animScale

    function resetAppearance() {
        adapter.fontFamily = "Google Sans Flex";
        adapter.fontScale = 1;
        adapter.colorSource = "wallpaper";
        adapter.accent = "#8fc7bb";
        adapter.scheme = "scheme-tonal-spot";
        adapter.dark = true;
        adapter.contrast = 0;
        adapter.radiusScale = 1;
        adapter.barHeight = 34;
        adapter.barMargin = 5;
        adapter.barGap = 3;
        adapter.panelAlpha = 1;
        adapter.animScale = 1;
    }

    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell/settings.json"
        printErrors: false // missing until the first change; defaults below apply
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter
            property bool nightLight: false
            property int nightTemp: 4500
            property bool keepAwake: false
            property bool dnd: false
            property var recentApps: []
            property string fontFamily: "Google Sans Flex"
            property real fontScale: 1
            property string colorSource: "wallpaper"
            property string accent: "#8fc7bb"
            property string scheme: "scheme-tonal-spot"
            property bool dark: true
            property real contrast: 0
            property real radiusScale: 1
            property int barHeight: 34
            property int barMargin: 5
            property int barGap: 3
            property bool showTray: true
            property real panelAlpha: 1
            property real animScale: 1
        }
    }
}
