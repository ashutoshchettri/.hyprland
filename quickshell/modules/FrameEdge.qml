import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.components

// A side of the frame: `Style.frame` px of surface plus the two inner corners next to it.
// Click-through; only the strip itself reserves room.
PanelWindow {
    id: root

    property bool onRight: false
    // mango can give the sides the whole screen height, which would put the corners under the bar and bottom strip.
    readonly property bool fullHeight: height >= screen.height

    anchors.top: true
    anchors.bottom: true
    anchors.left: !onRight
    anchors.right: onRight
    implicitWidth: Style.frame + Style.radius
    exclusiveZone: Style.frame
    color: "transparent"
    mask: Region {}
    WlrLayershell.namespace: "qs-frame"

    Rectangle {
        x: root.onRight ? Style.radius : 0
        width: Style.frame
        height: parent.height
        color: Colors.surface
    }
    InvertedCorner {
        size: Style.radius
        x: root.onRight ? 0 : Style.frame
        y: root.fullHeight ? Style.barStrip : 0
        color: Colors.surface
        rotation: root.onRight ? 90 : 0
    }
    InvertedCorner {
        size: Style.radius
        x: root.onRight ? 0 : Style.frame
        y: parent.height - height - (root.fullHeight ? Style.frame : 0)
        color: Colors.surface
        rotation: root.onRight ? 180 : 270
    }
}
