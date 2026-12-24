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
    property alias dndUntil: adapter.dndUntil // ms since epoch; 0 = until turned off
    property alias mutedApps: adapter.mutedApps // no popups from these
    property alias recentApps: adapter.recentApps // desktop entry ids, newest first (launcher)

    // Appearance, edited in Settings and read by Style and Colors.
    property alias fontFamily: adapter.fontFamily
    property alias fontScale: adapter.fontScale
    property alias dark: adapter.dark
    property alias radiusScale: adapter.radiusScale
    property alias barHeight: adapter.barHeight
    property alias barMargin: adapter.barMargin
    property alias barGap: adapter.barGap
    property alias showTray: adapter.showTray
    property alias panelAlpha: adapter.panelAlpha
    property alias animScale: adapter.animScale

    // Desktop overrides, written out by Desktop.qml.
    property alias wm: adapter.wm
    property alias monitors: adapter.monitors

    function resetAppearance() {
        adapter.fontFamily = "Space Grotesk";
        adapter.fontScale = 1;
        adapter.dark = true;
        adapter.radiusScale = 1;
        adapter.barHeight = 32;
        adapter.barMargin = 5;
        adapter.barGap = 6;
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
            property real dndUntil: 0
            property var mutedApps: []
            property var recentApps: []
            property string fontFamily: "Space Grotesk"
            property real fontScale: 1
            property bool dark: true
            property real radiusScale: 1
            property int barHeight: 32
            property int barMargin: 5
            property int barGap: 6
            property bool showTray: true
            property real panelAlpha: 1
            property real animScale: 1
            property var wm: ({})
            property var monitors: ({})
        }
    }
}
