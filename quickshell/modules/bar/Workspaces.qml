import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.services
import qs.components

// ◆ active, • others; brighter when occupied. Always shows 1-5.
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

            implicitWidth: 26
            implicitHeight: Style.barHeight
            Accessible.role: Accessible.Button
            Accessible.name: `Workspace ${wsId}`

            BarText {
                id: glyph
                anchors.centerIn: parent
                text: cell.isActive ? "◆" : "•"
                font.pixelSize: cell.isActive ? 15 : 13
                color: cell.isActive ? root.active : cell.ws?.urgent ? root.urgent : cell.ws ? (hover.hovered ? Colors.text : root.subtext) : (hover.hovered ? Colors.text : root.muted)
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
