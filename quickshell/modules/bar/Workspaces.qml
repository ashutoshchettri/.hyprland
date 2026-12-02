import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.services
import qs.components

// Workspace numbers: the active one in an accent pill, the rest bright when
// occupied, dim when empty, warning color when urgent. Always shows 1-5.
RowLayout {
    id: root

    required property ShellScreen screen
    required property color muted
    required property color subtext
    required property color active
    required property color urgent

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property int activeId: monitor?.activeWorkspace?.id ?? 1
    readonly property int count: Math.max(5, ...Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id))

    spacing: 0

    Repeater {
        model: root.count
        delegate: Item {
            id: cell
            required property int index
            readonly property int wsId: index + 1
            readonly property HyprlandWorkspace ws: Hyprland.workspaces.values.find(w => w.id === wsId) ?? null
            readonly property bool isActive: wsId === root.activeId

            implicitWidth: cell.isActive ? 42 : 26
            implicitHeight: Style.barHeight
            Behavior on implicitWidth { Anim { duration: Style.animFast } }
            Accessible.role: Accessible.Button
            Accessible.name: `Workspace ${wsId}`

            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 4
                height: 22
                radius: 2
                // Lean like the bar cells: shear x by the cell slant ratio.
                transform: Matrix4x4 {
                    matrix: Qt.matrix4x4(1, -Style.barSlant / Style.barHeight, 0, Style.barSlant / Style.barHeight * height / 2,
                                         0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                }
                color: cell.isActive ? root.active : "transparent"
                Behavior on color { CAnim {} }
            }
            BarText {
                anchors.centerIn: parent
                text: cell.wsId
                font.pixelSize: 13
                font.weight: cell.isActive || cell.ws ? Font.Bold : Font.Normal
                color: cell.isActive ? Colors.surface : cell.ws?.urgent ? root.urgent : cell.ws ? (hover.hovered ? Colors.text : root.subtext) : (hover.hovered ? Colors.text : Colors.alpha(root.muted, 0.8))
            }
            HoverHandler {
                id: hover
                cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
                // Hyprland runs the Lua config, so dispatches are Lua expressions.
                onTapped: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${cell.wsId} })`)
            }
        }
    }
}
