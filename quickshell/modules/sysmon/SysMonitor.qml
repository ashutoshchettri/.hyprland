import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs.services
import qs.components

// The dashboard's System tab: CPU, memory, disk, network and top processes.
ColumnLayout {
    id: root

    function gib(b) {
        return (b / 1073741824).toFixed(1);
    }
    function rate(b) {
        return b >= 1048576 ? `${(b / 1048576).toFixed(1)} MB/s` : `${Math.round(b / 1024)} kB/s`;
    }
    function since(s) {
        const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60);
        return d > 0 ? `${d}d ${h}h` : h > 0 ? `${h}h ${m}m` : `${m}m`;
    }

    // A flat row with its level under it.
    component Stat: ColumnLayout {
        id: stat
        property string icon
        property string label
        property string value
        property real fraction
        property bool warn: fraction > 0.85
        Layout.fillWidth: true
        spacing: 2

        PillRow {
            icon: stat.icon
            title: stat.label
            supporting: stat.value
            tint: stat.warn ? Colors.error : Colors.primary
            interactive: false
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: 64
            Layout.rightMargin: 12
            implicitHeight: 8
            radius: 4
            color: Colors.secondaryContainer
            Rectangle {
                height: parent.height
                radius: 4
                width: parent.width * Math.max(0, Math.min(1, stat.fraction))
                color: stat.warn ? Colors.error : Colors.primary
                Behavior on width { Anim {} }
            }
        }
    }

    spacing: 16

    Hero {
        label: `System · up ${root.since(SysStats.uptime)}`
        title: `${Math.round(SysStats.cpu * 100)}% CPU · ${Math.round(SysStats.temp)}°C`
        icon: "󰻠"
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        columnSpacing: 24
        rowSpacing: 12
        uniformCellWidths: true

        Stat {
            icon: "󰍛"
            label: "Memory"
            value: `${root.gib(SysStats.memUsed)} / ${root.gib(SysStats.memTotal)} GiB`
            fraction: SysStats.memTotal > 0 ? SysStats.memUsed / SysStats.memTotal : 0
        }
        Stat {
            visible: SysStats.swapTotal > 0
            icon: "󰾴"
            label: "Swap"
            value: `${root.gib(SysStats.swapUsed)} / ${root.gib(SysStats.swapTotal)} GiB`
            fraction: SysStats.swapTotal > 0 ? SysStats.swapUsed / SysStats.swapTotal : 0
        }
        Stat {
            icon: "󰋊"
            label: "Disk /"
            value: `${root.gib(SysStats.diskUsed)} / ${root.gib(SysStats.diskTotal)} GiB`
            fraction: SysStats.diskTotal > 0 ? SysStats.diskUsed / SysStats.diskTotal : 0
        }
        Stat {
            readonly property var bat: UPower.displayDevice
            readonly property bool charging: bat?.state === UPowerDeviceState.Charging
            visible: bat?.isLaptopBattery ?? false
            icon: charging ? "󰂄" : "󰁹"
            label: "Battery"
            value: {
                const pct = `${Math.round((bat?.percentage ?? 0) * 100)}%`;
                const s = charging ? bat.timeToFull : bat?.timeToEmpty ?? 0;
                const plugged = bat?.state === UPowerDeviceState.PendingCharge || bat?.state === UPowerDeviceState.FullyCharged;
                return s > 0 ? `${pct}  ·  ${root.since(s)} ${charging ? "to full" : "left"}` : plugged ? `${pct}  ·  plugged in` : pct;
            }
            fraction: bat?.percentage ?? 0
            warn: !charging && fraction <= 0.15
        }
        PillRow {
            icon: "󰛳"
            title: "Network"
            supporting: `↓ ${root.rate(SysStats.rxRate)}   ↑ ${root.rate(SysStats.txRate)}`
            interactive: false
        }
    }

    RowLayout {
        Layout.fillWidth: true
        SectionTitle {
            Layout.fillWidth: true
            text: "Top processes"
        }
        IconButton {
            icon: "󰄨"
            label: "Open btop"
            onClicked: {
                Visibility.closeAll();
                Quickshell.execDetached(["kitty", "--title", "btop", "btop"]);
            }
        }
    }

    // Flat on the page: no card behind lists.
    ColumnLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 4
        Layout.rightMargin: 12
        spacing: 6

        Repeater {
            model: SysStats.procs
            delegate: RowLayout {
                id: proc
                required property var modelData
                Layout.fillWidth: true
                StyledText {
                    Layout.fillWidth: true
                    text: proc.modelData.name
                    elide: Text.ElideRight
                    font.pixelSize: Style.textBody
                }
                StyledText {
                    Layout.preferredWidth: 90
                    horizontalAlignment: Text.AlignRight
                    text: `${proc.modelData.cpu.toFixed(1)}% CPU`
                    font.pixelSize: Style.textBody
                }
                StyledText {
                    Layout.preferredWidth: 100
                    horizontalAlignment: Text.AlignRight
                    text: `${proc.modelData.mem.toFixed(1)}% mem`
                    font.pixelSize: Style.textBody
                    color: Colors.textVariant
                }
            }
        }
    }
}
