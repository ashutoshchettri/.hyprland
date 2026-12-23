import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.components
import qs.modules.sysmon

// Opened from the Arch logo, with two tabs: Overview and System (the monitor).
// Overview, top left: greeting, a large clock, the date and a weather card.
// Top right: the month calendar.
// Bottom, only while a player exists: an edge-to-edge strip with the blurred
// album art, the visualizer, the track, seek bar and controls. With nothing
// playing the strip doesn't exist and the panel ends after the calendar.
DropPanel {
    id: root

    readonly property var player: Players.active
    readonly property bool media: player !== null
    readonly property bool system: Visibility.dashTab === "system"

    padding: 0
    onOpenChanged: if (open) {
        Weather.refresh();
        calendar.reset();
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ClippingRectangle {
        implicitWidth: 900
        implicitHeight: tabs.y + tabs.height + 56 + (root.system ? sys.implicitHeight : top.implicitHeight + (root.media ? strip.height : 0))
        radius: Style.radiusPanel
        color: "transparent"

        // Pill tab bar (DESIGN.md §2): the open tab is the darkest step.
        Rectangle {
            anchors.fill: tabs
            anchors.margins: -4
            radius: height / 2
            color: Colors.secondaryContainer
        }
        Row {
            id: tabs
            x: 28
            y: 20
            spacing: 4
            Repeater {
                model: [{ id: "overview", label: "Overview" }, { id: "system", label: "System" }]
                delegate: Rectangle {
                    id: tab
                    required property var modelData
                    readonly property bool on: Visibility.dashTab === modelData.id
                    implicitWidth: tabLabel.implicitWidth + 32
                    implicitHeight: 36
                    radius: height / 2
                    color: on ? Colors.surfaceContainerLowest : "transparent"
                    Behavior on color { CAnim {} }
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.label
                    StyledText {
                        id: tabLabel
                        anchors.centerIn: parent
                        text: tab.modelData.label
                        color: tab.on ? Colors.text : Colors.textVariant
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Visibility.dashTab = tab.modelData.id
                    }
                }
            }
        }

        SysMonitor {
            id: sys
            visible: root.system
            anchors.top: tabs.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 28
        }

        RowLayout {
            id: top
            visible: !root.system
            anchors.top: tabs.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 28
            spacing: 28

            // ---------- clock, date, weather ----------
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                RowLayout {
                    spacing: 10
                    StyledText {
                        // "hh" is only 12-hour when AP is in the same format string.
                        readonly property var parts: Qt.formatDateTime(clock.date, "hh mm AP").split(" ")
                        text: `${parts[0]}:<font color="${Colors.primary}">${parts[1]}</font>`
                        textFormat: Text.StyledText
                        font.pixelSize: Style.px(72)
                        font.letterSpacing: -2
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignBottom
                        Layout.bottomMargin: 14
                        text: Qt.formatDateTime(clock.date, "AP")
                        color: Colors.primary
                        font.pixelSize: Style.px(22)
                    }
                }
                StyledText {
                    Layout.topMargin: -4
                    text: Qt.formatDate(clock.date, "dddd, d MMMM yyyy")
                    font.pixelSize: Style.px(18)
                }

                Item { Layout.fillHeight: true; Layout.minimumHeight: 20 }

                Hero {
                    readonly property int hour: clock.date.getHours()
                    label: Weather.ready ? `${Weather.desc} · ↑ ${Weather.high}°  ↓ ${Weather.low}°` : "Weather"
                    title: Weather.ready ? `${Weather.temp}°` : Weather.failed ? "Unavailable" : "Loading…"
                    icon: Weather.ready ? Weather.icon(Weather.code, hour < 6 || hour >= 18) : "cloud"
                }
            }

            // ---------- calendar ----------
            MonthCalendar {
                id: calendar
                Layout.preferredWidth: 330
                Layout.alignment: Qt.AlignTop
            }
        }

        // ---------- now playing strip ----------
        Item {
            id: strip
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 176
            visible: root.media && !root.system

            Image {
                id: art
                anchors.fill: parent
                visible: false // drawn through the blur below
                source: root.player?.trackArtUrl ?? ""
                sourceSize.width: 500
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            MultiEffect {
                anchors.fill: parent
                visible: art.status === Image.Ready
                source: art
                blurEnabled: true
                blur: 1.0
                blurMax: 64
                saturation: 0.2
                autoPaddingEnabled: false
            }
            Rectangle {
                anchors.fill: parent
                color: art.status === Image.Ready ? Qt.rgba(0, 0, 0, 0.45) : Colors.surfaceContainer
            }
            RowLayout {
                anchors.fill: parent
                anchors.margins: 22
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                spacing: 22

                ClippingRectangle {
                    implicitWidth: 132
                    implicitHeight: 132
                    radius: Style.radius
                    color: Qt.rgba(0, 0, 0, 0.3)
                    Image {
                        anchors.fill: parent
                        source: art.source
                        sourceSize.width: 264
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Icon {
                        anchors.centerIn: parent
                        visible: art.status !== Image.Ready
                        text: "󰝚"
                        font.pixelSize: Style.px(44)
                        color: Qt.rgba(1, 1, 1, 0.6)
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    StyledText {
                        text: `Now playing · ${root.player?.identity ?? ""}`
                        color: Qt.rgba(1, 1, 1, 0.7)
                        font.pixelSize: Style.px(12)
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: root.player?.trackTitle || "Unknown title"
                        color: "white"
                        font.pixelSize: Style.px(22)
                        elide: Text.ElideRight
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: root.player?.trackArtist ?? ""
                        visible: text !== ""
                        color: Qt.rgba(1, 1, 1, 0.82)
                        elide: Text.ElideRight
                    }
                    SeekBar {
                        Layout.fillWidth: true
                        Layout.topMargin: 8
                        player: root.player
                    }
                }

                RowLayout {
                    spacing: 10
                    IconButton {
                        icon: "󰒮"
                        label: "Previous track"
                        fg: "white"
                        enabled: root.player?.canGoPrevious ?? false
                        onClicked: root.player.previous()
                    }
                    IconButton {
                        icon: root.player?.isPlaying ? "󰏤" : "󰐊"
                        label: "Play or pause"
                        size: 58
                        active: true
                        onClicked: root.player.togglePlaying()
                    }
                    IconButton {
                        icon: "󰒭"
                        label: "Next track"
                        fg: "white"
                        enabled: root.player?.canGoNext ?? false
                        onClicked: root.player.next()
                    }
                }
            }
        }
    }
}
