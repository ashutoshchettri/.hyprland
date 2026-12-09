import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// Opened from the power button. One click runs the action.
DropPanel {
    id: root

    origin: Item.TopRight
    spacing: 4

    Repeater {
        model: [
            { icon: "󰌾", label: "Lock", cmd: ["loginctl", "lock-session"] },
            { icon: "󰍃", label: "Log out", cmd: Niri.active ? ["niri", "msg", "action", "quit", "--skip-confirmation"] : ["hyprctl", "dispatch", "hl.dsp.exit()"] },
            { icon: "󰜉", label: "Reboot", cmd: ["systemctl", "reboot"] },
            { icon: "⏻", label: "Shut down", cmd: ["systemctl", "poweroff"] }
        ]
        delegate: Rectangle {
            id: item
            required property var modelData

            Layout.fillWidth: true
            implicitWidth: 250
            implicitHeight: 50
            radius: Style.radiusSmall
            color: mouse.containsMouse ? Colors.surfaceContainerHigh : "transparent"
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: modelData.label

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12
                Icon {
                    text: item.modelData.icon
                    color: Colors.primary
                }
                StyledText {
                    Layout.fillWidth: true
                    text: item.modelData.label
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    Visibility.closeAll();
                    Quickshell.execDetached(item.modelData.cmd);
                }
            }
        }
    }
}
