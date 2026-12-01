pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Toggles that survive shell restarts, stored in
// ~/.local/state/quickshell/settings.json. Services start from these values
// and write back on change (Cava, NightLight, Idle, Notifs).
Singleton {
    property alias visualizer: adapter.visualizer
    property alias nightLight: adapter.nightLight
    property alias nightTemp: adapter.nightTemp
    property alias keepAwake: adapter.keepAwake
    property alias dnd: adapter.dnd
    property alias recentApps: adapter.recentApps // desktop entry ids, newest first (launcher)

    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell/settings.json"
        printErrors: false // missing until the first change; defaults below apply
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter
            property bool visualizer: true
            property bool nightLight: false
            property int nightTemp: 4500
            property bool keepAwake: false
            property bool dnd: false
            property var recentApps: []
        }
    }
}
