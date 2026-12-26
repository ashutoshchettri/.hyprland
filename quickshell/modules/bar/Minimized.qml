import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.components

// mango: a pill per minimized window (SUPER+N) and per app that only pops over a workspace (named scratchpads in
// mango/conf/rules.conf; the dropdown terminal has its own pill). Left click shows or hides, right click closes.
Row {
    id: root

    spacing: Style.barGap

    Repeater {
        // Ids, not the window objects: those are new on every title change, which would rebuild the pills.
        model: ScriptModel {
            values: Mango.windows.filter(w => w.appid !== Terminal.appId && (w.is_minimized || w.is_namedscratchpad)).map(w => w.id).sort((a, b) => a - b)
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
                if (!win)
                    return;
                if (e.button === Qt.RightButton)
                    Mango.dispatch(`killclient client,${win.id}`);
                else if (win.is_namedscratchpad)
                    Mango.dispatch(`toggle_named_scratchpad,${win.appid},none,true`); // it runs already: nothing to start
                else
                    Mango.dispatch(`restore_minimized client,${win.id}`);
            }
            IconImage {
                implicitSize: Style.px(18)
                source: Quickshell.iconPath(pill.entry?.icon ?? pill.win?.appid ?? "", "application-x-executable")
            }
        }
    }
}
