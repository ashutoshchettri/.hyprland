import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// Opened from the Arch logo: CPU, memory, disk, network and top processes.
DropPanel {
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
                font.pixelSize: 12
            }
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 6
            radius: 3
            color: Colors.surfaceContainerHighest
            Rectangle {
                height: parent.height
                radius: 3
                width: parent.width * Math.max(0, Math.min(1, stat.fraction))
                color: stat.fraction > 0.85 ? Colors.error : Colors.primary
                Behavior on width { Anim {} }
            }
        }
    }

    origin: Item.TopLeft
    spacing: 14

    RowLayout {
        Layout.fillWidth: true
        spacing: 12
        Icon {
            text: ""
            font.pixelSize: 26
            color: Colors.primary
        }
        ColumnLayout {
            spacing: 0
            StyledText {
                text: "System"
                font.pixelSize: 16
                font.weight: Font.Bold
            }
            StyledText {
                text: `Up ${root.since(SysStats.uptime)}`
                color: Colors.textVariant
                font.pixelSize: 11
            }
        }
        Item { Layout.fillWidth: true }
        IconButton {
            icon: "󰄨"
            label: "Open btop"
            onClicked: {
                Visibility.closeAll();
                Quickshell.execDetached(["footclient", "--title", "btop", "btop"]);
            }
        }
    }

    Stat {
        Layout.preferredWidth: 320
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
            font.pixelSize: 12
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: procs.implicitHeight + 20
        radius: Style.radiusSmall
        color: Colors.surfaceContainer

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
                    font.pixelSize: 11
                    color: Colors.textVariant
                }
                StyledText {
                    Layout.preferredWidth: 50
                    horizontalAlignment: Text.AlignRight
                    text: "CPU"
                    font.pixelSize: 11
                    color: Colors.textVariant
                }
                StyledText {
                    Layout.preferredWidth: 50
                    horizontalAlignment: Text.AlignRight
                    text: "MEM"
                    font.pixelSize: 11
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
                        font.pixelSize: 12
                    }
                    StyledText {
                        Layout.preferredWidth: 50
                        horizontalAlignment: Text.AlignRight
                        text: parent.modelData.cpu.toFixed(1) + "%"
                        font.pixelSize: 12
                    }
                    StyledText {
                        Layout.preferredWidth: 50
                        horizontalAlignment: Text.AlignRight
                        text: parent.modelData.mem.toFixed(1) + "%"
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}
