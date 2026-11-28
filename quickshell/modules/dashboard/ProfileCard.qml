import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.components

// Avatar (click to change), greeting, name and user@host.
Card {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }

    implicitWidth: 240

    Item { Layout.fillHeight: true }

    ClippingRectangle {
        id: avatar
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: 104
        implicitHeight: 104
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
            font.pixelSize: 56
            color: Colors.textOnPrimaryContainer
        }
        // Hover: change picture
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, 0.5)
            opacity: avatarMouse.containsMouse ? 1 : 0
            Behavior on opacity { Anim { duration: Style.animFast } }
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 2
                Icon {
                    Layout.alignment: Qt.AlignHCenter
                    text: "󰄄"
                    font.pixelSize: 22
                    color: "white"
                }
                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Change"
                    font.pixelSize: 12
                    color: "white"
                }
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
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 8
        spacing: 2
        StyledText {
            readonly property int hour: clock.date.getHours()
            Layout.alignment: Qt.AlignHCenter
            text: hour < 5 ? "Good night" : hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening"
            color: Colors.textVariant
            font.pixelSize: 13
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            Layout.maximumWidth: 200
            text: Profile.name
            font.pixelSize: 20
            font.weight: Font.Bold
            elide: Text.ElideRight
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            visible: Profile.host !== ""
            text: `${Profile.user}@${Profile.host}`
            color: Colors.textVariant
            font.pixelSize: 13
        }
    }

    Item { Layout.fillHeight: true }
}
