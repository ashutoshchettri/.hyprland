import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// Opened from the power button: a row of big tiles in the middle of the screen.
// ←/→ (or H/L, Tab) or hover to pick, Enter or click to run, 1-4 to run directly, Esc to close.
DropPanel {
    id: root

    readonly property var actions: [
        { icon: "󰌾", label: "Lock", cmd: ["loginctl", "lock-session"] },
        { icon: "󰍃", label: "Log out", cmd: Niri.active ? ["niri", "msg", "action", "quit", "--skip-confirmation"] : ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { icon: "󰜉", label: "Reboot", cmd: ["systemctl", "reboot"], danger: true },
        { icon: "⏻", label: "Shut down", cmd: ["systemctl", "poweroff"], danger: true }
    ]
    property int current: 0 // the highlighted tile; the first one each time the menu opens

    function run(i) {
        Visibility.closeAll();
        Quickshell.execDetached(actions[i].cmd);
    }

    origin: Item.Center
    padding: 20
    onOpenChanged: if (open)
        current = 0

    Keys.onPressed: e => {
        if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab || e.key === Qt.Key_L)
            current = (current + 1) % actions.length;
        else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab || e.key === Qt.Key_H)
            current = (current - 1 + actions.length) % actions.length;
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
            run(current);
        else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_4)
            run(e.key - Qt.Key_1);
        else
            return;
        e.accepted = true;
    }

    RowLayout {
        spacing: 14

        Repeater {
            model: root.actions
            delegate: Rectangle {
                id: tile
                required property var modelData
                required property int index
                readonly property bool active: root.current === index
                readonly property color accent: modelData.danger ? Colors.error : Colors.primary

                implicitWidth: 132
                implicitHeight: 148
                radius: Style.radius
                color: active ? Colors.surfaceContainerHigh : "transparent"
                border.width: active ? 2 : 0
                border.color: Colors.alpha(accent, 0.7)
                scale: active ? 1.04 : 1
                Behavior on color { CAnim {} }
                Behavior on scale { Anim { duration: Style.animFast } }
                Accessible.role: Accessible.Button
                Accessible.name: modelData.label

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 14

                    // The icon sits in a circle that fills with the accent color when the tile is picked.
                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 64
                        implicitHeight: 64
                        radius: width / 2
                        color: tile.active ? tile.accent : Colors.surfaceContainerHigh
                        Behavior on color { CAnim {} }
                        Icon {
                            anchors.centerIn: parent
                            text: tile.modelData.icon
                            color: tile.active ? Colors.surface : tile.accent
                            font.pixelSize: Style.px(28)
                        }
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: tile.modelData.label
                        font.pixelSize: Style.px(16)
                        color: tile.active ? Colors.text : Colors.textVariant
                    }
                }
                StyledText {
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: 10
                    text: tile.index + 1
                    color: Colors.outline
                    font.pixelSize: Style.px(12)
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: root.current = tile.index
                    onClicked: root.run(tile.index)
                }
            }
        }
    }
}
