pragma Singleton
import QtQuick
import Quickshell

// Focus timer for the dashboard: 25 minutes, pause and reset. Not kept across shell restarts.
Singleton {
    id: root

    readonly property int length: 25 * 60
    property int left: length
    property bool running: false
    property real end: 0 // wall clock, so sleep doesn't stretch the session

    readonly property string clock: `${Math.floor(left / 60)}:${String(left % 60).padStart(2, "0")}`

    function toggle() {
        if (left === 0)
            left = length;
        running = !running;
        if (running)
            end = Date.now() + left * 1000;
    }
    function reset() {
        running = false;
        left = length;
    }

    Timer {
        running: root.running
        interval: 500
        repeat: true
        onTriggered: {
            root.left = Math.max(0, Math.round((root.end - Date.now()) / 1000));
            if (root.left === 0) {
                root.running = false;
                Quickshell.execDetached(["notify-send", "-a", "Focus", "Focus session done", "Take a break."]);
            }
        }
    }
}
