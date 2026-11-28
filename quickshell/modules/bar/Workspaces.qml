import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.services
import qs.components

// Active workspace is an accent capsule, the others round dots (brighter when
// occupied, urgent in the warning color). Always shows 1-5.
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

            // Full bar height so the small dots stay easy to click.
            implicitWidth: mark.width + 10
            implicitHeight: Style.barHeight
            Accessible.role: Accessible.Button
            Accessible.name: `Workspace ${wsId}`

            Rectangle {
                id: mark
                anchors.centerIn: parent
                width: cell.isActive ? 24 : 8
                height: 8
                radius: height / 2
                color: cell.isActive ? root.active : cell.ws?.urgent ? root.urgent : cell.ws ? (hover.hovered ? Colors.text : root.subtext) : (hover.hovered ? Colors.text : Colors.alpha(root.muted, 0.6))
                Behavior on width { Anim { duration: Style.animFast } }
                Behavior on color { CAnim {} }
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
