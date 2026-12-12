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
    // niri workspaces belong to one monitor each, so 1-5 are the named workspaces ws1-ws5 (odd on the laptop, even
    // on the external monitor, niri/config.kdl). Pill `id` is the one named ws<id>, on any monitor.
    function niriFor(id) {
        return Niri.workspaces.find(w => w.name === `ws${id}`);
    }
    // The pill of the workspace this monitor shows; none while it shows an unnamed one.
    readonly property var niriShown: Niri.workspaces.find(w => w.output === screen.name && w.is_active)
    readonly property int activeId: Mango.active ? Mango.activeTag(screen.name) : Niri.active ? (niriShown?.name?.startsWith("ws") ? Number(niriShown.name.slice(2)) : 0) : (monitor?.activeWorkspace?.id ?? 1)
    readonly property int count: Niri.active || Mango.active ? 5 : Math.max(5, ...Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id))

    // The workspace's state ({urgent}) if it has windows, else null.
    function info(id) {
        if (Mango.active)
            return Mango.tag(id);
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
                color: cell.isActive ? root.active : cell.ws?.urgent ? root.urgent : cell.ws ? root.subtext : Colors.alpha(root.muted, 0.45)
                Behavior on width { Anim { duration: Style.animFast } }
                Behavior on color { CAnim {} }
            }
            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
                // Hyprland runs the Lua config, so dispatches are Lua expressions.
                onTapped: Mango.active ? Quickshell.execDetached(["sh", `${Quickshell.env("HOME")}/.config/mango/ws.sh`, "view", String(cell.wsId)]) : Niri.active ? Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", `ws${cell.wsId}`]) : Hyprland.dispatch(`hl.dsp.focus({ workspace = ${cell.wsId} })`)
            }
        }
    }
}
