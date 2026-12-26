import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.components

// Makes mango's dropdown terminal look like a drawer. The terminal is a real window, so its programs survive a
// shell restart; this click-through layer only fills its rounded corners where it meets the frame and adds the fillets.
PanelWindow {
    id: root

    // Used instead of `screen`, which re-notifies when the window maps: a binding loop.
    required property ShellScreen monitor
    readonly property var term: Mango.windows.find(w => w.appid === Terminal.appId && w.is_visible && w.monitor === monitor.name) ?? null
    // Moved away from the bar by hand, it is an ordinary floating window again.
    readonly property bool docked: term !== null && term.y - monitor.y <= Style.barStrip && term.x + term.width >= monitor.x + monitor.width - Style.frame
    readonly property int r: Style.radius
    readonly property int cover: r + 3 // over the window's own corners; the overlap hides the antialiased seam
    // The compositor dims unfocused windows (dim_unfocused_color in mango/conf/look.conf).
    readonly property color fill: term?.is_focused ? Colors.surface : Qt.tint(Colors.surface, "#26000000")

    screen: monitor
    anchors.top: true
    anchors.right: true
    margins.top: Style.barStrip
    margins.right: Style.frame
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: (term?.width ?? 0) + r
    implicitHeight: (term?.height ?? 0) + r
    visible: docked
    color: "transparent"
    mask: Region {}
    WlrLayershell.namespace: "qs-terminal-corners"

    Item {
        id: corners
        readonly property real termLeft: root.term ? root.term.x - root.monitor.x - (root.monitor.width - Style.frame - width) : 0
        readonly property real termBottom: root.term ? root.term.y - root.monitor.y - Style.barStrip + root.term.height : 0

        anchors.fill: parent
        // Appears once the terminal has slid in (animation_duration_open in mango/conf/look.conf).
        opacity: 0
        SequentialAnimation {
            running: root.docked
            PropertyAction { target: corners; property: "opacity"; value: 0 }
            PauseAnimation { duration: 200 }
            Anim { target: corners; property: "opacity"; to: 1; duration: Style.animFast }
        }

        InvertedCorner { size: root.r; color: root.fill; x: corners.termLeft - root.r; rotation: 90 } // fillet under the bar
        InvertedCorner { size: root.cover; color: root.fill; x: corners.termLeft }
        InvertedCorner { size: root.cover; color: root.fill; x: corners.width - root.cover; rotation: 90 }
        InvertedCorner { size: root.cover; color: root.fill; x: corners.width - root.cover; y: corners.termBottom - root.cover; rotation: 180 }
        InvertedCorner { size: root.r; color: root.fill; x: corners.width - root.r; y: corners.termBottom; rotation: 90 } // fillet at the right edge
    }
}
