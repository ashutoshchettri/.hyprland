pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Audio spectrum for the island: runs cava (data/cava.ini) only while a
// player is playing and the control-center toggle is on; `values` holds 80
// bar heights in 0-100.
Singleton {
    id: root

    property bool enabled: Settings.visualizer // control center toggle, remembered
    onEnabledChanged: Settings.visualizer = enabled
    property var values: []
    readonly property bool active: enabled && (Players.active?.isPlaying ?? false)

    Process {
        command: ["cava", "-p", Quickshell.shellPath("data/cava.ini")]
        running: root.active
        stdout: SplitParser {
            onRead: line => root.values = line.split(";").filter(s => s !== "").map(Number)
        }
        onRunningChanged: if (!running)
            root.values = []
    }
}
