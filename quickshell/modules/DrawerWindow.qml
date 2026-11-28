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
    default property DropPanel panel

    readonly property bool open: Visibility.current === name && Visibility.screen === screen

    anchors.top: true
    anchors.left: alignLeft
    anchors.right: alignRight
    margins.top: Style.barMargin
    margins.left: Style.barMargin
    margins.right: Style.barMargin
    exclusionMode: ExclusionMode.Normal // Auto would reserve its height and push windows down
    implicitWidth: panel.implicitWidth
    implicitHeight: panel.implicitHeight
    visible: open || panel.panel.visible
    color: "transparent"
    WlrLayershell.namespace: `qs-${name}`
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    onPanelChanged: {
        panel.parent = contentItem;
        panel.anchors.fill = contentItem;
    }
    Binding {
        target: root.panel
        property: "open"
        value: root.open
    }
}
