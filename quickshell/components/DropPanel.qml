import QtQuick
import QtQuick.Layouts
import qs.services

// Floating card for a drawer. Under the bar (any origin but Center) it sits
// flush against the bar, square on top and rounded below, and opens by sliding
// down out of the bar line, revealed by a clip like the volume / brightness
// OSD (standard easing, 350 ms in, 200 ms out). Centered menus fade in while
// scaling from 96%. Only position, clip and opacity animate, so nothing is
// re-laid-out per frame. Children go into a ColumnLayout; Escape closes every
// drawer.
Item {
    id: root

    property bool open: false
    property int origin: Item.Top // Top, TopLeft, TopRight or Center
    property alias spacing: column.spacing
    property int padding: Style.padding // 0 for edge-to-edge content
    default property alias content: column.data
    readonly property Item panel: panelRect
    readonly property bool dropDown: origin !== Item.Center
    // True while any part of the panel is on screen; the window maps only then.
    readonly property bool shown: progress > 0.001

    // 0 = hidden, 1 = shown
    property real progress: open ? 1 : 0
    Behavior on progress {
        // Material standard easing: starts gently and spreads the motion evenly.
        // (Emphasized decelerate covered ~25% in the first frame and read as a jump.)
        NumberAnimation {
            duration: root.open ? 350 : 200
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.open ? [0.2, 0, 0, 1, 1, 1] : [0.3, 0, 1, 1, 1, 1]
        }
    }

    implicitWidth: panelRect.width
    implicitHeight: panelRect.height

    onOpenChanged: if (open)
        panelRect.forceActiveFocus()

    // Drop-downs: only the part of the panel below the bar line shows.
    Item {
        id: reveal
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.dropDown ? Math.round(panelRect.height * root.progress) : parent.height
        clip: root.dropDown

        Rectangle {
            id: panelRect

            // Slides down with the reveal, bottom edge first.
            y: root.dropDown ? reveal.height - height : 0
            width: column.implicitWidth + root.padding * 2
            height: column.implicitHeight + root.padding * 2
            // Stays "visible" at opacity 0, so its content is prepared for the GPU while
            // the window settles, not on the first animation frame (that cost ~25 ms
            // and made the first frame jump).
            opacity: root.dropDown ? (root.shown ? 1 : 0) : root.progress
            scale: root.dropDown ? 1 : 0.96 + 0.04 * root.progress
            color: Colors.alpha(Colors.surface, Style.panelAlpha)
            topLeftRadius: root.dropDown ? 0 : Style.radius
            topRightRadius: root.dropDown ? 0 : Style.radius
            bottomLeftRadius: Style.radius
            bottomRightRadius: Style.radius
            border.width: root.dropDown ? 0 : 1
            border.color: Colors.surfaceContainerHighest

            Keys.onEscapePressed: Visibility.closeAll()

            ColumnLayout {
                id: column
                anchors.centerIn: parent
                spacing: 12
            }
        }
    }
}
