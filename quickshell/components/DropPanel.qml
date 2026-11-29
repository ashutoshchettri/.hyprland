import QtQuick
import QtQuick.Layouts
import qs.services

// Floating card that drops out of the bar with Material 3 motion: fades in
// while sliding down from the bar and scaling from 96% (emphasized decelerate,
// 300 ms), and leaves faster (emphasized accelerate, 200 ms). Only opacity,
// scale and position animate, so nothing is re-laid-out per frame.
// Children go into a ColumnLayout; Escape closes every drawer.
Item {
    id: root

    property bool open: false
    property int origin: Item.Top // Top, TopLeft, TopRight or Center (scale origin)
    property alias spacing: column.spacing
    default property alias content: column.data
    readonly property Item panel: panelRect

    // 0 = hidden, 1 = shown
    property real progress: open ? 1 : 0
    Behavior on progress {
        NumberAnimation {
            duration: root.open ? 300 : 200
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.open ? [0.05, 0.7, 0.1, 1, 1, 1] : [0.3, 0, 0.8, 0.15, 1, 1]
        }
    }

    implicitWidth: panelRect.width
    implicitHeight: panelRect.height

    onOpenChanged: if (open)
        panelRect.forceActiveFocus()

    Rectangle {
        id: panelRect

        width: column.implicitWidth + Style.padding * 2
        height: column.implicitHeight + Style.padding * 2
        visible: root.progress > 0.001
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
