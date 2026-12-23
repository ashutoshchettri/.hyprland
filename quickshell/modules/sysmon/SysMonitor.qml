import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs.services
import qs.components

// The dashboard's System tab: gauges, CPU history and threads, top processes, network.
ColumnLayout {
    id: root

    readonly property var battery: UPower.devices.values.find(d => d.isLaptopBattery) ?? null
    property int armed: 0 // pid whose end button was clicked once

    function span(n) {
        return Math.floor((width - 11 * 8) / 12 * n + (n - 1) * 8);
    }
    function gib(b) {
        return (b / 1073741824).toFixed(b < 10737418240 ? 1 : 0);
    }
    function size(b) {
        return b >= 1073741824 ? `${(b / 1073741824).toFixed(1)} GB` : `${Math.round(b / 1048576)} MB`;
    }
    function rate(b) {
        return b >= 1048576 ? [(b / 1048576).toFixed(1), "MB/s"] : [Math.round(b / 1024), "KB/s"];
    }
    function terminal(command) {
        Visibility.current = "";
        Quickshell.execDetached(["kitty", "--hold", "sh", "-c", command]);
    }

    spacing: 8
    onVisibleChanged: if (visible)
        SysStats.checkUpdates()

    Timer {
        running: root.armed !== 0
        interval: 3000
        onTriggered: root.armed = 0
    }

    // Today sets the dashboard's height; the graph row takes up the difference.
    RowLayout {
        Layout.fillHeight: false
        spacing: 8
        Gauge {
            Layout.preferredWidth: root.span(3)
            heading: "CPU"
            value: SysStats.cpu
            note: `${Math.round(SysStats.temp)}°C · ${SysStats.cores.length} threads`
        }
        Gauge {
            Layout.preferredWidth: root.span(3)
            heading: "Memory"
            value: SysStats.memTotal > 0 ? SysStats.memUsed / SysStats.memTotal : 0
            note: `${root.gib(SysStats.memUsed)} of ${root.gib(SysStats.memTotal)} GB`
        }
        Gauge {
            Layout.preferredWidth: root.span(3)
            heading: "Disk"
            value: SysStats.diskTotal > 0 ? SysStats.diskUsed / SysStats.diskTotal : 0
            note: `${root.gib(SysStats.diskUsed)} of ${root.gib(SysStats.diskTotal)} GB`
        }
        Gauge {
            Layout.preferredWidth: root.span(3)
            heading: "Battery"
            value: root.battery?.percentage ?? 0
            note: !root.battery ? "No battery" : (root.battery.state === UPowerDeviceState.Charging ? "Charging" : root.battery.state === UPowerDeviceState.Discharging ? "On battery" : "Plugged in") + (root.battery.healthSupported ? ` · health ${Math.round(root.battery.healthPercentage)}%` : "")
        }
    }

    RowLayout {
        spacing: 8
        Tile {
            Layout.preferredWidth: root.span(8)
            heading: "CPU, last 60 seconds"
            BarGraph {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: 96
                values: SysStats.cpuHistory
                slots: 30
            }
        }
        Tile {
            Layout.preferredWidth: root.span(4)
            heading: "Per thread"
            BarGraph {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: 96
                values: SysStats.cores
            }
        }
    }

    RowLayout {
        Layout.fillHeight: false
        spacing: 8
        Tile {
            Layout.preferredWidth: root.span(6)
            heading: "Top processes"
            Repeater {
                model: SysStats.procs
                delegate: RowLayout {
                    id: proc
                    required property var modelData
                    readonly property bool armed: root.armed === modelData.pid
                    Layout.fillWidth: true
                    spacing: 12
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        StyledText {
                            Layout.fillWidth: true
                            text: proc.modelData.name
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            font.pixelSize: Style.textBody
                        }
                        StyledText {
                            text: proc.armed ? "Click again to end it" : root.size(proc.modelData.rss)
                            font.pixelSize: Style.textLabel
                            color: proc.armed ? Colors.error : Colors.textVariant
                        }
                    }
                    StyledText {
                        text: `${proc.modelData.cpu.toFixed(1)}%`
                        font.pixelSize: Style.textBody
                        font.weight: Font.Medium
                    }
                    // Two clicks, so a slip can't end a program and lose its work.
                    IconButton {
                        size: 32
                        icon: "close"
                        label: `End ${proc.modelData.name}`
                        fg: proc.armed ? Colors.error : Colors.textVariant
                        onClicked: {
                            if (!proc.armed) {
                                root.armed = proc.modelData.pid;
                                return;
                            }
                            Quickshell.execDetached(["kill", String(proc.modelData.pid)]);
                            root.armed = 0;
                        }
                    }
                }
            }
        }
        Tile {
            Layout.preferredWidth: root.span(6)
            heading: "Network"
            RowLayout {
                spacing: 24
                Repeater {
                    model: [[root.rate(SysStats.rxRate), "down"], [root.rate(SysStats.txRate), "up"]]
                    delegate: ColumnLayout {
                        required property var modelData
                        spacing: 0
                        StyledText {
                            text: modelData[0][0]
                            font.pixelSize: Style.px(30)
                        }
                        StyledText {
                            text: `${modelData[0][1]} ${modelData[1]}`
                            font.pixelSize: Style.textLabel
                            color: Colors.textVariant
                        }
                    }
                }
            }
            BarGraph {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                // Scaled to the busiest sample, with a 100 KB/s floor so idle noise stays low.
                values: SysStats.netHistory.map(v => v / Math.max(102400, ...SysStats.netHistory))
                slots: 30
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                spacing: 8
                PillButton {
                    icon: "mop"
                    text: "Clear package cache"
                    onClicked: root.terminal("yay -Sc")
                }
                PillButton {
                    icon: "system_update_alt"
                    text: SysStats.updates < 0 ? "Update" : SysStats.updates === 0 ? "Up to date" : `${SysStats.updates} updates`
                    onClicked: {
                        SysStats.checked = 0;
                        root.terminal("yay -Syu");
                    }
                }
            }
        }
    }
}
