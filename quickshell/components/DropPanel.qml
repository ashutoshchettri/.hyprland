import QtQuick
import QtQuick.Layouts
import qs.services

// Floating card that drops out of the bar with Material 3 motion: fades in
// while sliding down from the bar and scaling from 96% (standard easing,
// 350 ms), and leaves faster (standard accelerate, 200 ms). Only opacity,
// scale and position animate, so nothing is re-laid-out per frame.
// Children go into a ColumnLayout; Escape closes every drawer.
Item {
    id: root

    property bool open: false
    property int origin: Item.Top // Top, TopLeft, TopRight or Center (scale origin)
    property alias spacing: column.spacing
    property int padding: Style.padding // 0 for edge-to-edge content
    default property alias content: column.data
    readonly property Item panel: panelRect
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

    Rectangle {
        id: panelRect

        width: column.implicitWidth + root.padding * 2
        height: column.implicitHeight + root.padding * 2
        // Stays "visible" at opacity 0, so its content is prepared for the GPU while
        // the window settles, not on the first animation frame (that cost ~25 ms
        // and made the first frame jump).
        opacity: root.progress
        scale: 0.96 + 0.04 * root.progress
        transformOrigin: root.origin
        // Drop-downs slide down out of the bar; centered panels only scale.
        transform: Translate {
            y: root.origin === Item.Center ? 0 : -12 * (1 - root.progress)
        }
        color: Colors.alpha(Colors.surface, Style.panelAlpha)
        radius: Style.radius
        border.width: 1
        border.color: Colors.surfaceContainerHighest

        Keys.onEscapePressed: Visibility.closeAll()

        ColumnLayout {
            id: column
            anchors.centerIn: parent
            spacing: 12
        }
    }
}
