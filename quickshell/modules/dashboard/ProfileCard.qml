import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.components

// Avatar (click to change), greeting and name.
Card {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 16

        ClippingRectangle {
            id: avatar
            implicitWidth: 84
            implicitHeight: 84
            radius: width / 2
            color: Colors.primaryContainer
            Accessible.role: Accessible.Button
            Accessible.name: "Change profile picture"

            Image {
                id: face
                anchors.fill: parent
                source: Profile.avatar
                cache: false
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 256
                sourceSize.height: 256
                visible: status === Image.Ready
            }
            // Generic avatar until ~/.face exists.
            Icon {
                anchors.centerIn: parent
                visible: face.status !== Image.Ready
                text: "󰀄"
                font.pixelSize: 44
                color: Colors.textOnPrimaryContainer
            }
            // Hover: change picture
            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.5)
                opacity: avatarMouse.containsMouse ? 1 : 0
                Behavior on opacity { Anim { duration: Style.animFast } }
                Icon {
                    anchors.centerIn: parent
                    text: "󰄄"
                    font.pixelSize: 22
                    color: "white"
                }
            }
            MouseArea {
                id: avatarMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Visibility.toggleLauncher("avatar")
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            StyledText {
                readonly property int hour: clock.date.getHours()
                text: hour < 5 ? "Good night," : hour < 12 ? "Good morning," : hour < 18 ? "Good afternoon," : "Good evening,"
                color: Colors.textVariant
            }
            StyledText {
                Layout.fillWidth: true
                text: Profile.name
                font.pixelSize: 24
                font.weight: Font.Bold
                elide: Text.ElideRight
            }
        }
    }
}
