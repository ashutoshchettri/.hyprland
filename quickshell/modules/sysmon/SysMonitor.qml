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

    component Stat: ColumnLayout {
        id: stat
        property string icon
        property string label
        property string value
        property real fraction
        property bool warn: fraction > 0.85
        Layout.fillWidth: true
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Icon {
                text: stat.icon
                color: Colors.primary
            }
            StyledText {
                text: stat.label
            }
            Item { Layout.fillWidth: true }
            StyledText {
                text: stat.value
                color: Colors.textVariant
                font.pixelSize: Style.px(15)
            }
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 6
            radius: 4
            color: Colors.surfaceContainerHighest
            Rectangle {
                height: parent.height
                radius: 4
                width: parent.width * Math.max(0, Math.min(1, stat.fraction))
                color: stat.warn ? Colors.error : Colors.primary
                Behavior on width { Anim {} }
            }
        }
    }

    spacing: 14

    RowLayout {
        Layout.fillWidth: true
        spacing: 12
        Icon {
            text: ""
            font.pixelSize: Style.px(32)
            color: Colors.primary
        }
        ColumnLayout {
            spacing: 0
            StyledText {
                text: "System"
                font.pixelSize: Style.px(20)
            }
            StyledText {
                text: `Up ${root.since(SysStats.uptime)}`
                color: Colors.textVariant
                font.pixelSize: Style.px(14)
            }
        }
        Item { Layout.fillWidth: true }
        IconButton {
            icon: "󰄨"
            label: "Open btop"
            onClicked: {
                Visibility.closeAll();
                Quickshell.execDetached(["kitty", "--title", "btop", "btop"]);
            }
        }
    }

    Stat {
        Layout.preferredWidth: 400
        icon: "󰻠"
        label: "CPU"
        value: `${Math.round(SysStats.cpu * 100)}%  ·  ${Math.round(SysStats.temp)}°C`
        fraction: SysStats.cpu
    }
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

    RowLayout {
        Layout.fillWidth: true
        spacing: 10
        Icon {
            text: "󰛳"
            color: Colors.primary
        }
        StyledText {
            text: "Network"
        }
        Item { Layout.fillWidth: true }
        StyledText {
            text: `󰇚 ${root.rate(SysStats.rxRate)}   󰕒 ${root.rate(SysStats.txRate)}`
            color: Colors.textVariant
            font.pixelSize: Style.px(15)
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: procs.implicitHeight + 20
        radius: Style.radiusSmall
        color: Colors.alpha(Colors.surfaceContainer, Style.cardAlpha)

        ColumnLayout {
            id: procs
            anchors.fill: parent
            anchors.margins: 10
            spacing: 4

            RowLayout {
                Layout.fillWidth: true
                StyledText {
                    Layout.fillWidth: true
                    text: "Top processes"
                    font.pixelSize: Style.px(14)
                    color: Colors.textVariant
                }
                StyledText {
                    Layout.preferredWidth: 62
                    horizontalAlignment: Text.AlignRight
                    text: "CPU"
                    font.pixelSize: Style.px(14)
                    color: Colors.textVariant
                }
                StyledText {
                    Layout.preferredWidth: 62
                    horizontalAlignment: Text.AlignRight
                    text: "MEM"
                    font.pixelSize: Style.px(14)
                    color: Colors.textVariant
                }
            }
            Repeater {
                model: SysStats.procs
                delegate: RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    StyledText {
                        Layout.fillWidth: true
                        text: parent.modelData.name
                        elide: Text.ElideRight
                        font.pixelSize: Style.px(15)
                    }
                    StyledText {
                        Layout.preferredWidth: 62
                        horizontalAlignment: Text.AlignRight
                        text: parent.modelData.cpu.toFixed(1) + "%"
                        font.pixelSize: Style.px(15)
                    }
                    StyledText {
                        Layout.preferredWidth: 62
                        horizontalAlignment: Text.AlignRight
                        text: parent.modelData.mem.toFixed(1) + "%"
                        font.pixelSize: Style.px(15)
                    }
                }
            }
        }
    }
}
