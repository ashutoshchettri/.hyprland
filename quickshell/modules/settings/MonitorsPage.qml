import QtQuick
import Quickshell.Io
import qs.services
import qs.components

// Settings > Monitors: mode and scale per screen, read with wlr-randr and saved as mango monitor rules.
Page {
    id: root
    heading: "Monitors"

    property bool active: false
    property var monitors: []
    property bool failed: false
    onActiveChanged: if (active)
        read.running = true

    function label(m) {
        return `${m.width}x${m.height} @ ${m.refresh.toFixed(2)} Hz`;
    }
    function save(mon, mode, scale) {
        Desktop.setMonitor(mon.name, `width:${mode.width},height:${mode.height},refresh:${mode.refresh},x:${mon.position.x},y:${mon.position.y},scale:${scale}`);
        reread.restart();
    }

    // After mango has reloaded.
    Timer {
        id: reread
        interval: 1500
        onTriggered: read.running = true
    }
    Process {
        id: read
        command: ["sh", "-c", "wlr-randr --json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.monitors = JSON.parse(text).filter(m => m.enabled);
                    root.failed = false;
                } catch (e) {
                    root.failed = true;
                }
            }
        }
    }

    StyledText {
        visible: !Mango.active || root.failed
        text: !Mango.active ? "These settings apply to mango only." : "Needs wlr-randr: sudo pacman -S wlr-randr"
        color: Colors.textVariant
    }
    Repeater {
        model: Mango.active ? root.monitors : []
        delegate: Group {
            id: card
            required property var modelData
            readonly property var mode: modelData.modes.find(m => m.current) ?? modelData.modes[0]

            Picker {
                label: `${card.modelData.name} mode`
                value: root.label(card.mode)
                options: [...new Set(card.modelData.modes.map(m => root.label(m)))]
                onPicked: v => root.save(card.modelData, card.modelData.modes.find(m => root.label(m) === v), card.modelData.scale)
            }
            Picker {
                label: `${card.modelData.name} scale`
                value: String(card.modelData.scale)
                options: ["1", "1.25", "1.5", "1.75", "2"]
                onPicked: v => root.save(card.modelData, card.mode, v)
            }
            Line {
                label: "Saved override"
                hint: Settings.monitors[card.modelData.name] ? "Using the mode picked here" : "Using mango/conf/monitors.conf"
                Choice {
                    visible: !!Settings.monitors[card.modelData.name]
                    text: "Remove"
                    onClicked: {
                        Desktop.setMonitor(card.modelData.name, "");
                        reread.restart();
                    }
                }
            }
        }
    }
}
