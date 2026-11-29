import QtQuick
import QtQuick.Layouts
import qs.services

// Floating card that pops out of the bar, after mewline's dynamic island:
// it grows from a bar-sized pill at its origin into the full panel with a
// springy overshoot (mewline uses cubic-bezier(0.5, 0.25, 0, 1.25), 250 ms), corners easing
// from pill to panel radius, content fading in once the shape is mostly open.
// Children go into a ColumnLayout; Escape closes every drawer.
Item {
    id: root

    property bool open: false
    property int origin: Item.Top // Top, TopLeft, TopRight or Center
    property alias spacing: column.spacing
    default property alias content: column.data
    readonly property Item panel: panelRect

    readonly property real fullW: column.implicitWidth + Style.padding * 2
    readonly property real fullH: column.implicitHeight + Style.padding * 2
    readonly property real startW: Math.min(fullW, 140)
    readonly property real startH: Math.min(fullH, Style.barHeight)
    readonly property bool fromLeft: origin === Item.TopLeft
    readonly property bool fromRight: origin === Item.TopRight
    readonly property bool centered: origin === Item.Center

    // Room for the overshoot so it isn't clipped by the window edge.
    readonly property real padX: Math.ceil(fullW * 0.06) + 4
    readonly property real padY: Math.ceil(fullH * 0.1) + 4

    // 0 = closed pill, 1 = open panel; briefly > 1 during the overshoot.
    property real progress: open ? 1 : 0
    Behavior on progress {
        // Qt's BezierSpline won't go past 1, so the overshoot comes from OutBack
        // (overshoot 1.2 peaks ~5% past full size, like mewline's 1.25 control point).
        NumberAnimation {
            duration: root.open ? 280 : 180
            easing.type: root.open ? Easing.OutBack : Easing.InCubic
            easing.overshoot: 1.2
        }
    }

    implicitWidth: fullW + (fromLeft ? 0 : padX) + (fromRight ? 0 : padX) + (fromLeft || fromRight ? padX : 0)
    implicitHeight: fullH + padY * (centered ? 2 : 1)

    onOpenChanged: if (open)
        panelRect.forceActiveFocus()

    Rectangle {
        id: panelRect

        width: root.startW + (root.fullW - root.startW) * root.progress
        height: root.startH + (root.fullH - root.startH) * root.progress
        x: root.fromLeft ? 0 : root.fromRight ? root.width - width : (root.width - width) / 2
        y: root.centered ? (root.height - height) / 2 : 0
        visible: root.progress > 0.001
        clip: true
        color: Colors.alpha(Colors.surface, Style.panelAlpha)
        radius: Math.min(height / 2, Style.radius)
        border.width: 1
        border.color: Colors.surfaceContainerHighest

        Keys.onEscapePressed: Visibility.closeAll()

        // Content keeps its final size and position; the growing shape reveals it.
        ColumnLayout {
            id: column
            x: Style.padding + (root.fromLeft ? 0 : root.fromRight ? panelRect.width - root.fullW : (panelRect.width - root.fullW) / 2)
            y: Style.padding + (root.centered ? (panelRect.height - root.fullH) / 2 : 0)
            spacing: 12
            opacity: Math.max(0, Math.min(1, (root.progress - 0.5) * 2))
        }
    }
}
