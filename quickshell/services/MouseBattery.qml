pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Mouse battery (VXE via atkctl), polled once a minute.
Singleton {
    id: root

    property string text: "󰍽 --"
    property string tip: "Mouse battery"
    property bool ok: false
    readonly property string percent: text.slice(text.lastIndexOf(" ") + 1)

    Process {
        id: proc
        command: [Quickshell.shellPath("scripts/mouse-battery.sh")]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const j = JSON.parse(text);
                    root.text = j.text;
                    root.ok = j.class !== "unavailable";
                    root.tip = j.tooltip || "Mouse battery";
                } catch (e) {
                    console.warn(`mouse-battery.sh: unreadable output: ${e}`);
                }
            }
        }
    }
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: proc.running = true
    }
}
