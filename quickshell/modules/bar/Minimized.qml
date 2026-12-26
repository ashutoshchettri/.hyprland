import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.components

// mango: a pill per hidden window, of any app (SUPER+N hides, SUPER+SHIFT+N brings the last one back; the dropdown
// terminal has its own pill). Left click brings it back to the current workspace, right click closes it.
Row {
    id: root

    spacing: Style.barGap

    Repeater {
        // Ids, not the window objects: those are new on every title change, which would rebuild the pills.
        model: ScriptModel {
            values: Mango.hidden.map(w => w.id).sort((a, b) => a - b)
        }
        delegate: Seg {
            id: pill
            required property int modelData
            readonly property var win: Mango.windows.find(w => w.id === modelData) ?? null
            readonly property var entry: DesktopEntries.heuristicLookup(win?.appid ?? "")

            wide: true
            interactive: true
            buttons: Qt.LeftButton | Qt.RightButton
            tooltip: win?.title || win?.appid || ""
            Accessible.role: Accessible.Button
            Accessible.name: tooltip
            onClicked: e => {
                e.button === Qt.RightButton ? Mango.dispatch(`killclient client,${modelData}`) : Mango.restore(modelData);
            }
            IconImage {
                implicitSize: Style.px(18)
                source: Quickshell.iconPath(pill.entry?.icon ?? pill.win?.appid ?? "", "application-x-executable")
            }
        }
    }
}
