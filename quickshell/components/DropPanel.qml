import QtQuick
import QtQuick.Layouts
import qs.services

// Panel that drops out from under the bar. Attached (the default for drawers, set by
// DrawerWindow): the surface color with no border; it slides down from under the bar
// (standard easing, 350 ms in, 200 ms out). A panel flush with the right screen edge
// (flushRight) has a square top-right corner and a fillet below it; a full-height one
// (side) slides in from that edge instead.
// Not attached (centered menus): a floating card that fades in while scaling from 96%.
// Only opacity, scale and position animate, so nothing is re-laid-out per frame.
// Children go into a ColumnLayout; Escape closes every drawer.
Item {
    id: root

    property bool open: false
    property bool attached: false
    property bool flushRight: false
    property bool flushLeft: false
    property bool side: false // full height between the frame strips; slides in from the right (needs flushRight)
    property int origin: Item.Top // Top, TopLeft, TopRight or Center (scale origin, not attached)
    property alias spacing: column.spacing
    property int padding: Style.padding // 0 for edge-to-edge content
    default property alias content: column.data
    readonly property Item panel: panelRect
    readonly property int fillet: Style.radius
    // True while any part of the panel is on screen; the window maps only then.
    readonly property bool shown: progress > 0.001

    // The card's slide offset; the blur region in DrawerWindow follows it (a Region ignores transforms).
    readonly property real slideX: side ? (panelRect.width + fillet) * (1 - progress) : 0
    readonly property real slideY: side ? 0 : attached ? -(panelRect.height + fillet) * (1 - progress)
        : origin === Item.Center ? 0 : -12 * (1 - progress)

    // 0 = hidden, 1 = shown
    property real progress: open ? 1 : 0
    Behavior on progress {
        // Eases in and out evenly (see Style.standard); closing is a little faster than opening.
        NumberAnimation {
            duration: root.open ? 350 : 220
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.open ? Style.drawerSpring : Style.standard
        }
    }

    // Attached panels leave room for their fillets (the window is sized from these).
    implicitWidth: attached ? panelRect.width + fillet * (flushRight || flushLeft ? 1 : 2) : panelRect.width
    // The extra fillet below an attached panel is room for the spring's overshoot.
    implicitHeight: side ? 0 : attached ? panelRect.height + fillet : panelRect.height

    onOpenChanged: if (open)
        panelRect.forceActiveFocus()

    readonly property bool liquid: blob.status === Loader.Ready
    Loader {
        id: blob
        anchors.fill: parent
        active: root.attached && !root.flushLeft
        source: "BlobBackground.qml"
        onLoaded: item.drop = root
    }

    Rectangle {
        id: panelRect

        x: root.attached && !root.flushLeft ? root.fillet : 0
        width: column.implicitWidth + root.padding * 2
        height: root.side ? root.height : column.implicitHeight + root.padding * 2
        // Stays "visible" at opacity 0, so its content is prepared for the GPU while
        // the window settles, not on the first animation frame (that cost ~25 ms
        // and made the first frame jump).
        opacity: root.attached ? 1 : root.progress
        scale: root.attached ? 1 : 0.96 + 0.04 * root.progress
        transformOrigin: root.origin
        // Attached: slides out from under the bar (the window clips it there). Floating
        // drop-downs slide down 12 px; centered panels only scale.
        transform: Translate {
            x: root.slideX
            y: root.slideY
        }
        readonly property color surface: Colors.alpha(Colors.surface, Style.panelAlpha)
        color: root.liquid ? "transparent" : surface
        // Attached: square wherever it meets the frame, round only on its free corners.
        radius: Style.radiusPanel
        topLeftRadius: root.attached ? 0 : radius
        topRightRadius: root.attached ? 0 : radius
        bottomLeftRadius: root.side || (root.attached && root.flushLeft) ? 0 : radius
        bottomRightRadius: root.attached && root.flushRight ? 0 : radius
        border.width: root.attached ? 0 : 1
        border.color: Colors.surfaceContainerHighest

        Keys.onEscapePressed: Visibility.closeAll()

        // Fillets, drawn outside the panel's own bounds so they move with it.
        InvertedCorner {
            visible: !root.liquid && root.attached && !root.flushLeft
            size: root.fillet
            x: -root.fillet
            color: panelRect.surface
            rotation: 90 // under the bar, left of the panel
        }
        InvertedCorner {
            visible: !root.liquid && root.attached && !root.flushRight
            size: root.fillet
            x: panelRect.width
            color: panelRect.surface // under the bar, right of the panel
        }
        InvertedCorner {
            visible: !root.liquid && root.attached && root.flushLeft
            size: root.fillet
            y: panelRect.height
            color: panelRect.surface // against the panel's bottom edge and the left frame edge
        }
        InvertedCorner {
            visible: !root.liquid && root.attached && root.flushRight && !root.side
            size: root.fillet
            x: panelRect.width - root.fillet
            y: panelRect.height
            color: panelRect.surface
            rotation: 90 // against the panel's bottom edge and the right screen edge
        }
        InvertedCorner {
            visible: !root.liquid && root.side
            size: root.fillet
            x: -root.fillet
            y: panelRect.height - root.fillet
            color: panelRect.surface
            rotation: 180 // against the bottom screen edge and the panel's left edge
        }

        ColumnLayout {
            id: column
            anchors.centerIn: parent
            width: root.side ? parent.width - root.padding * 2 : implicitWidth
            height: root.side ? parent.height - root.padding * 2 : implicitHeight
            spacing: 12
        }
    }
}
