pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Power profile through the power-profiles D-Bus API (net.hadess.PowerProfiles),
// provided here by tlp-pd on top of TLP. Hidden in the UI while unavailable.
Singleton {
    id: root

    property bool available: false
    property string profile: "" // "power-saver" | "balanced" | "performance"
    readonly property var busArgs: ["--system", "net.hadess.PowerProfiles", "/net/hadess/PowerProfiles", "net.hadess.PowerProfiles", "ActiveProfile"]

    function refresh() {
        getter.running = true;
    }
    function set(p) {
        profile = p;
        setter.command = ["busctl", "set-property", ...busArgs, "s", p];
        setter.running = true;
    }

    Component.onCompleted: refresh()

    Process {
        id: getter
        command: ["busctl", "get-property", ...root.busArgs]
        stdout: StdioCollector {
            // output: s "balanced"
            onStreamFinished: {
                const m = text.match(/"([^"]+)"/);
                root.available = m !== null;
                if (m)
                    root.profile = m[1];
            }
        }
    }
    Process {
        id: setter
        onExited: root.refresh()
    }
}
