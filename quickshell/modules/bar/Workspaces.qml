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
    // niri workspaces are numbered per monitor (idx); Hyprland's are global (id).
    readonly property var niriWs: Niri.workspaces.filter(w => w.output === screen.name)
    // The pill number of a niri workspace: the 1-5 of its name (ws1-ws5), else its position.
    function niriNum(w) {
        return w.name?.startsWith("ws") ? Number(w.name.slice(2)) : w.idx;
    }
    // niri's workspace for pill `id`: the one named ws<id>, else an unnamed one at that position.
    function niriFor(id) {
        return niriWs.find(w => w.name === `ws${id}`) ?? niriWs.find(w => !w.name && w.idx === id);
    }
    readonly property int activeId: Niri.active ? (niriWs.find(w => w.is_active) ? niriNum(niriWs.find(w => w.is_active)) : 1) : (monitor?.activeWorkspace?.id ?? 1)
    readonly property int count: Niri.active ? Math.max(5, ...niriWs.map(niriNum)) : Math.max(5, ...Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id))

    // The workspace's state ({urgent}) if it has windows, else null.
    function info(id) {
        if (!Niri.active)
            return Hyprland.workspaces.values.find(w => w.id === id) ?? null;
        const w = niriFor(id);
        return w && Niri.windows.some(x => x.workspace_id === w.id) ? { urgent: w.is_urgent } : null;
    }

    spacing: 0

    Repeater {
        model: root.count
        delegate: Item {
            id: cell
            required property int index
            readonly property int wsId: index + 1
            readonly property var ws: root.info(wsId)
            readonly property bool isActive: wsId === root.activeId

            implicitWidth: cell.isActive ? 38 : 22
            implicitHeight: Style.barHeight
            Behavior on implicitWidth { Anim { duration: Style.animFast } }
            Accessible.role: Accessible.Button
            Accessible.name: `Workspace ${wsId}`

            // A dot per workspace: a wide accent capsule when active, a bright dot when it has
            // windows, a dim one when empty, tinted when urgent.
            Rectangle {
                anchors.centerIn: parent
                width: cell.isActive ? 24 : 8
                height: 8
                radius: height / 2
                color: cell.isActive ? root.active : cell.ws?.urgent ? root.urgent : cell.ws ? (hover.hovered ? Colors.text : root.subtext) : (hover.hovered ? root.subtext : Colors.alpha(root.muted, 0.45))
                Behavior on width { Anim { duration: Style.animFast } }
                Behavior on color { CAnim {} }
            }
            HoverHandler {
                id: hover
                cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
                // Hyprland runs the Lua config, so dispatches are Lua expressions.
                onTapped: Niri.active ? Niri.focusWorkspace(root.screen.name, root.niriFor(cell.wsId)?.name ?? cell.wsId) : Hyprland.dispatch(`hl.dsp.focus({ workspace = ${cell.wsId} })`)
            }
        }
    }
}
