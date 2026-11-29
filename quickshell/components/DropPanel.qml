import QtQuick
import QtQuick.Layouts
import qs.services

// Card for a drawer. Under the bar (any origin but Center) it grows out of the
// bar's solid band like the volume / brightness OSD grows out of the screen
// edge: square where it meets the band, concave corners blending it into the
// band, and, when it sits against a screen edge (edgeLeft / edgeRight), flush
// with that edge with a concave corner below. It opens by sliding down out of
// the band through a clip (standard easing, 350 ms in, 200 ms out).
// Centered menus instead fade in while scaling from 96%.
// Only position, clip and opacity animate, so nothing is re-laid-out per frame.
// Children go into a ColumnLayout; Escape closes every drawer.
Item {
    id: root

    property bool open: false
    property int origin: Item.Top // Top, TopLeft, TopRight or Center
    property bool edgeLeft: false // flush with the left screen edge
    property bool edgeRight: false // flush with the right screen edge
    property alias spacing: column.spacing
    property int padding: Style.padding // 0 for edge-to-edge content
    default property alias content: column.data
    readonly property Item panel: panelRect
    readonly property bool dropDown: origin !== Item.Center
    // True while any part of the panel is on screen; the window maps only then.
    readonly property bool shown: progress > 0.001

    readonly property int r: Style.radius
    readonly property int leftCorner: dropDown && !edgeLeft ? r : 0
    readonly property int rightCorner: dropDown && !edgeRight ? r : 0
    readonly property int bottomCorner: dropDown && (edgeLeft || edgeRight) ? r : 0
    readonly property color fill: Colors.alpha(Colors.surface, Style.panelAlpha)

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

    implicitWidth: leftCorner + panelRect.width + rightCorner
    implicitHeight: panelRect.height + bottomCorner

    onOpenChanged: if (open)
        panelRect.forceActiveFocus()

    Item {
        id: reveal
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.dropDown ? Math.round(root.implicitHeight * root.progress) : parent.height
        clip: root.dropDown

        // Joints with the bar band; they stay put while the panel slides.
        InvertedCorner {
            visible: root.leftCorner > 0
            x: 0
            rotation: 90
            size: root.r
            color: root.fill
        }
        InvertedCorner {
            visible: root.rightCorner > 0
            x: root.leftCorner + panelRect.width
            size: root.r
            color: root.fill
        }

        Item {
            id: slider
            // Drop-downs slide down with the reveal, bottom edge first.
            y: root.dropDown ? reveal.height - root.implicitHeight : 0
            width: root.implicitWidth
            height: root.implicitHeight

            Rectangle {
                id: panelRect

                x: root.leftCorner
                width: column.implicitWidth + root.padding * 2
                height: column.implicitHeight + root.padding * 2
                // Stays "visible" at opacity 0, so its content is prepared for the GPU while
                // the window settles, not on the first animation frame (that cost ~25 ms
                // and made the first frame jump).
                opacity: root.dropDown ? (root.shown ? 1 : 0) : root.progress
                scale: root.dropDown ? 1 : 0.96 + 0.04 * root.progress
                color: root.fill
                topLeftRadius: root.dropDown ? 0 : root.r
                topRightRadius: root.dropDown ? 0 : root.r
                bottomLeftRadius: root.edgeLeft ? 0 : root.r
                bottomRightRadius: root.edgeRight ? 0 : root.r
                border.width: root.dropDown ? 0 : 1
                border.color: Colors.surfaceContainerHighest

                Keys.onEscapePressed: Visibility.closeAll()

                ColumnLayout {
                    id: column
                    anchors.centerIn: parent
                    spacing: 12
                }
            }

            // Joint with the screen edge below a panel that sits against it.
            InvertedCorner {
                visible: root.bottomCorner > 0
                x: root.edgeLeft ? 0 : panelRect.width - root.r
                y: panelRect.height
                rotation: root.edgeLeft ? 0 : 90
                size: root.r
                color: root.fill
            }
        }
    }
}
