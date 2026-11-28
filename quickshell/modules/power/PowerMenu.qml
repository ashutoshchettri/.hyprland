import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// Opened from the power button. Destructive actions need a second click within 3 s.
DropPanel {
    id: root

    origin: Item.TopRight
    spacing: 4

    Repeater {
        model: [
            { icon: "󰌾", label: "Lock", cmd: ["loginctl", "lock-session"], confirm: false },
            { icon: "󰍃", label: "Log out", cmd: ["hyprctl", "dispatch", "hl.dsp.exit()"], confirm: true },
            { icon: "󰜉", label: "Reboot", cmd: ["systemctl", "reboot"], confirm: true },
            { icon: "⏻", label: "Shut down", cmd: ["systemctl", "poweroff"], confirm: true }
        ]
        delegate: Rectangle {
            id: item
            required property var modelData
            property bool armed: false

            // Disarm whenever the menu closes, so a reopened menu never fires on one click.
            Connections {
                target: root
                function onOpenChanged() {
                    item.armed = false;
                }
            }

            Layout.fillWidth: true
            implicitWidth: 250
            implicitHeight: 50
            radius: Style.radiusSmall
            color: armed ? Colors.error : mouse.containsMouse ? Colors.surfaceContainerHigh : "transparent"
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
                    color: item.armed ? Colors.textOnError : Colors.primary
                }
                StyledText {
                    Layout.fillWidth: true
                    text: item.armed ? `Click again to ${item.modelData.label.toLowerCase()}` : item.modelData.label
                    color: item.armed ? Colors.textOnError : Colors.text
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (item.modelData.confirm && !item.armed) {
                        item.armed = true;
                        disarm.restart();
                        return;
                    }
                    item.armed = false;
                    Visibility.closeAll();
                    Quickshell.execDetached(item.modelData.cmd);
                }
            }
            Timer {
                id: disarm
                interval: 3000
                onTriggered: item.armed = false
            }
        }
    }
}
