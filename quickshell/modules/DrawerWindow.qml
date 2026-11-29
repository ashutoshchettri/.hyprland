import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.components

// Layer surface for one DropPanel drawer, flush under the bar (centered ones
// float mid-screen). Mapped only
// while the panel is visible; open while Visibility.current === name on this
// screen. Keyboard focus is OnDemand: Exclusive makes Hyprland clear the
// focus grab the moment it activates.
PanelWindow {
    id: root

    required property string name
    property bool alignLeft: false
    property bool alignRight: false
    property bool centered: false // middle of the screen, not under the bar
    default property DropPanel panel

    readonly property bool open: Visibility.current === name && Visibility.screen === screen

    anchors.top: !centered
    anchors.left: alignLeft
    anchors.right: alignRight
    margins.top: centered ? Style.barMargin : 0 // touch the bar's bottom edge
    // Edge drawers sit flush with the screen edge, the OSD way.
    margins.left: 0
    margins.right: 0
    // Auto would reserve its height and push windows down; centered menus sit over everything.
    exclusionMode: centered ? ExclusionMode.Ignore : ExclusionMode.Normal
    implicitWidth: panel.implicitWidth
    implicitHeight: panel.implicitHeight
    visible: open || panel.shown
    color: "transparent"
    // Only the visible panel takes input; the room left for the pop-out overshoot doesn't.
    mask: Region { item: root.panel.panel }
    WlrLayershell.namespace: `qs-${name}`
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    onPanelChanged: {
        panel.parent = contentItem;
        panel.anchors.fill = contentItem;
    }
    Binding {
        target: root.panel
        property: "edgeLeft"
        value: root.alignLeft
    }
    Binding {
        target: root.panel
        property: "edgeRight"
        value: root.alignRight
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
}
