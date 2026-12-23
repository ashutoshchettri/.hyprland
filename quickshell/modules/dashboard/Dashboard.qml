import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.components
import qs.modules.sysmon

// Opened from the clock pill. Three tabs: Today (tiles), System (the monitor) and Media
// (cover, player picker and controls).
DropPanel {
    id: root

    readonly property string tabId: Visibility.dashTab

    padding: 0
    onOpenChanged: if (open) {
        Weather.refresh();
        today.reset();
    }

    ClippingRectangle {
        implicitWidth: 1000
        // As tall as the tallest tab, always: resizing the window on a tab switch flickers.
        implicitHeight: tabs.height + 36 + Math.max(sys.implicitHeight, today.implicitHeight, media.implicitHeight)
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

        Media {
            id: media
            visible: root.tabId === "media"
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: (tabs.y + tabs.height) / 2
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 12
        }
    }
}
