pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Seconds per app today: the focused niri or mango window, sampled every 10 s while unlocked.
// Kept in ~/.local/state/quickshell/screentime.json; starts over each day.
// shortcut: idle time with the screen unlocked counts too; use IdleMonitor if the totals run high.
Singleton {
    id: root

    readonly property int step: 10
    readonly property var apps: adapter.day === today() ? adapter.apps : ({})
    readonly property int total: Object.values(apps).reduce((a, b) => a + b, 0)
    readonly property var top: Object.entries(apps).sort((a, b) => b[1] - a[1]) // [[app, seconds]]

    function today() {
        return Qt.formatDate(new Date(), "yyyy-MM-dd");
    }
    function fmt(s) {
        return s >= 3600 ? `${Math.floor(s / 3600)}h ${Math.floor(s % 3600 / 60)}m` : `${Math.floor(s / 60)}m`;
    }
    function sample() {
        const app = Mango.active ? Mango.windows.find(w => w.is_focused)?.appid : Niri.windows.find(w => w.is_focused)?.app_id;
        if (!app || Lock.locked)
            return;
        const day = today();
        const apps = Object.assign({}, adapter.day === day ? adapter.apps : {});
        apps[app] = (apps[app] ?? 0) + step;
        adapter.apps = apps;
        adapter.day = day;
    }

    Timer {
        running: Niri.active || Mango.active
        interval: root.step * 1000
        repeat: true
        onTriggered: root.sample()
    }
    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell/screentime.json"
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter
            property string day: ""
            property var apps: ({})
        }
    }
}
