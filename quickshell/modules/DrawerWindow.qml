import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.components

// Layer surface for one DropPanel drawer, hanging under the bar. Mapped only
// while the panel is visible; open while Visibility.current === name on this
// screen. Keyboard focus is OnDemand: Exclusive makes Hyprland clear the
// focus grab the moment it activates.
PanelWindow {
    id: root

    required property string name
    property bool alignLeft: false
    property bool alignRight: false
    property bool centered: false // middle of the screen, not under the bar
    property bool blur: true // ask the compositor to blur behind the panel
    property bool tall: false // right drawer that fills the height between the frame strips
    default property DropPanel panel

    // Fixed at creation: `open` decides `visible`, and mapping the window re-notifies
    // `screen`, so reading it inside `open` made a binding loop.
    property string screenName: ""
    Component.onCompleted: screenName = screen?.name ?? ""
    readonly property bool open: Visibility.current === name && Visibility.screen?.name === screenName

    anchors.top: !centered
    margins.top: 0 // flush with the frame
    anchors.bottom: tall
    anchors.left: alignLeft
    anchors.right: alignRight
    // Auto would reserve its height and push windows down; centered menus sit over everything.
    exclusionMode: centered ? ExclusionMode.Ignore : ExclusionMode.Normal
    implicitWidth: panel.implicitWidth
    implicitHeight: tall ? 0 : panel.implicitHeight
    visible: open || panel.shown
    color: "transparent"
    // No input mask: the panel slides in by a transform, which a Region does not follow, so a
    // mask taken from the panel ends up outside the window and nothing is clickable.
    WlrLayershell.namespace: `qs-${name}`
    // Compositor blur behind the panel only (ext-background-effect); the panel slides by a transform, so the
    // region trails it during the ~300 ms slide.
    BackgroundEffect.blurRegion: blur ? panelBlur : null
    Region {
        id: panelBlur
        item: blurRect
        radius: Style.radiusPanel

        // The concave fillets (DropPanel) are blurred too, or their color differs from the panel. Each is
        // the corner square minus the circle that rounds it, so the blur follows the curve.
        Region {
            readonly property bool on: root.panel.attached && root.panel.flushRight && !root.panel.side
            x: root.fx + root.panel.panel.width - root.fillet; y: root.fy + root.panel.panel.height
            width: on ? root.fillet : 0; height: on ? root.fillet : 0
            Region {
                x: root.fx + root.panel.panel.width - 2 * root.fillet; y: root.fy + root.panel.panel.height
                width: 2 * root.fillet; height: 2 * root.fillet
                shape: RegionShape.Ellipse
                intersection: Intersection.Subtract
            }
        }
        Region {
            readonly property bool on: root.panel.side
            x: root.fx - root.fillet; y: root.fy + root.panel.panel.height - root.fillet
            width: on ? root.fillet : 0; height: on ? root.fillet : 0
            Region {
                x: root.fx - 2 * root.fillet; y: root.fy + root.panel.panel.height - 2 * root.fillet
                width: 2 * root.fillet; height: 2 * root.fillet
                shape: RegionShape.Ellipse
                intersection: Intersection.Subtract
            }
        }
    }
    readonly property real fillet: Style.radius
    readonly property real fx: root.panel.panel.x + root.panel.slideX // the card's left edge, as it slides
    readonly property real fy: root.panel.panel.y + root.panel.slideY // the card's top edge
    // Tracks the card as it slides; the panel Item itself is the whole window and never moves.
    property Item blurRect: Item {
        parent: root.contentItem
        x: root.panel.panel.x + root.panel.slideX
        y: root.panel.panel.y + root.panel.slideY
        width: root.panel.panel.width
        height: root.panel.panel.height
    }
    WlrLayershell.layer: WlrLayer.Overlay // above the click-catching backdrop (Drawers.qml)
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    onPanelChanged: {
        panel.parent = contentItem;
        panel.anchors.fill = contentItem;
    }
    // A freshly mapped window needs ~20-30 ms to draw its first frame; starting
    // the animation at once made the first visible frame jump to ~27%. So the
    // panel starts animating only once the window is up and has had time to draw.
    property bool ready: false
    onOpenChanged: {
        if (!open)
            ready = false;
        else if (backingWindowVisible)
            settle.restart();
    }
    onBackingWindowVisibleChanged: {
        if (backingWindowVisible && open)
            settle.restart();
        else if (!backingWindowVisible)
            ready = false;
    }
    Timer {
        id: settle
        interval: 40
        onTriggered: root.ready = root.open
    }

    Binding {
        target: root.panel
        property: "open"
        value: root.open && root.ready
    }
    // Drawers hang from the frame (flush with the strips they sit against); centered menus float.
    Binding {
        target: root.panel
        property: "attached"
        value: !root.centered
    }
    Binding {
        target: root.panel
        property: "flushRight"
        value: root.alignRight
    }
    Binding {
        target: root.panel
        property: "flushLeft"
        value: root.alignLeft
    }
    Binding {
        target: root.panel
        property: "side"
        value: root.tall
    }
}
