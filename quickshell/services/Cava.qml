pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Audio spectrum for the island: runs cava (data/cava.ini) only while a
// player is playing; `values` holds 24 bar heights in 0-100.
Singleton {
    id: root

    property var values: []
    readonly property bool active: Players.active?.isPlaying ?? false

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
