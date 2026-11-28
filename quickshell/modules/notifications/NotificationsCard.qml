import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

Card {
    RowLayout {
        Layout.fillWidth: true
        StyledText {
            text: "Notifications"
            font.weight: Font.DemiBold
        }
        StyledText {
            visible: Notifs.history.length > 0
            text: Notifs.history.length
            color: Colors.textVariant
        }
        Item { Layout.fillWidth: true }
        Rectangle {
            visible: Notifs.history.length > 0
            implicitHeight: 35
            implicitWidth: clearLabel.implicitWidth + 24
            radius: 18
            color: clearMouse.containsMouse ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: "Clear all notifications"
            StyledText {
                id: clearLabel
                anchors.centerIn: parent
                text: "Clear all"
                font.pixelSize: 15
            }
            MouseArea {
                id: clearMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifs.clearAll()
            }
        }
    }

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 8
        Layout.bottomMargin: 8
        visible: Notifs.history.length === 0
        spacing: 10
        Icon {
            text: "󰂚"
            color: Colors.outline
            font.pixelSize: 25
        }
        StyledText {
            text: "All caught up"
            color: Colors.textVariant
        }
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 300)
        visible: count > 0
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            values: Notifs.history
        }
        delegate: NotifCard {
            width: list.width
            fill: Colors.surfaceContainerHigh
        }
        add: Transition {
            Anim { property: "opacity"; from: 0; to: 1 }
        }
        remove: Transition {
            Anim { property: "x"; to: list.width }
            Anim { property: "opacity"; to: 0 }
        }
        displaced: Transition {
            Anim { property: "y" }
        }
    }
}
