import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.components
import qs.modules.sysmon

// Opened from the clock pill. Three tabs: Today (tiles), System (the monitor) and Media
// (blurred album art, visualizer, seek bar and controls).
DropPanel {
    id: root

    readonly property var player: Players.active
    readonly property string tabId: Visibility.dashTab

    padding: 0
    onOpenChanged: if (open) {
        Weather.refresh();
        today.reset();
    }

    ClippingRectangle {
        implicitWidth: 1000
        implicitHeight: tabs.height + 36 + (root.tabId === "system" ? sys.implicitHeight : root.tabId === "media" ? strip.height : today.implicitHeight)
        radius: Math.round(28 * Settings.radiusScale)
        color: "transparent"

        // The open tab's pill, gliding between tabs.
        Rectangle {
            readonly property Item target: tabRepeater.count > 0 ? tabRepeater.itemAt(["overview", "system", "media"].indexOf(root.tabId)) : null
            x: tabs.x + (target?.x ?? 0)
            y: tabs.y
            width: target?.width ?? 0
            height: tabs.height
            radius: height / 2
            color: Colors.secondaryContainer
            Behavior on x { enabled: root.open; Anim { duration: Style.anim } }
            Behavior on width { enabled: root.open; Anim { duration: Style.anim } }
        }
        Row {
            id: tabs
            anchors.horizontalCenter: parent.horizontalCenter
            y: 12
            spacing: 4
            Repeater {
                id: tabRepeater
                model: [{ id: "overview", label: "Today", icon: "dashboard" }, { id: "system", label: "System", icon: "monitoring" }, { id: "media", label: "Media", icon: "music_note" }]
                delegate: Rectangle {
                    id: tab
                    required property var modelData
                    readonly property bool on: Visibility.dashTab === modelData.id
                    implicitWidth: tabRow.implicitWidth + 48
                    implicitHeight: 40
                    radius: height / 2
                    color: "transparent"
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.label
                    Row {
                        id: tabRow
                        anchors.centerIn: parent
                        spacing: 8
                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: tab.modelData.icon
                            color: tab.on ? Colors.textOnSecondaryContainer : Colors.textVariant
                        }
                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: tab.modelData.label
                            font.pixelSize: Style.textBody
                            font.weight: Font.Medium
                            color: tab.on ? Colors.textOnSecondaryContainer : Colors.textVariant
                        }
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
            visible: root.tabId === "system"
            anchors.top: tabs.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 12
        }

        Today {
            id: today
            visible: root.tabId === "overview"
            anchors.top: tabs.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 12
        }

        // ---------- now playing strip ----------
        Item {
            id: strip
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 176
            visible: root.tabId === "media"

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
                        text: "music_note"
                        font.pixelSize: Style.px(44)
                        color: Qt.rgba(1, 1, 1, 0.6)
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    StyledText {
                        text: root.player ? `Now playing · ${root.player.identity}` : "Nothing playing"
                        color: Qt.rgba(1, 1, 1, 0.7)
                        font.pixelSize: Style.px(12)
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: root.player ? root.player.trackTitle || "Unknown title" : ""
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
                        icon: "skip_previous"
                        label: "Previous track"
                        fg: "white"
                        enabled: root.player?.canGoPrevious ?? false
                        onClicked: root.player.previous()
                    }
                    IconButton {
                        icon: root.player?.isPlaying ? "pause" : "play_arrow"
                        label: "Play or pause"
                        size: 58
                        active: true
                        onClicked: root.player.togglePlaying()
                    }
                    IconButton {
                        icon: "skip_next"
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
