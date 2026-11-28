import QtQuick
import qs.services

// Diagonal edge between two segments, replacing the waybar Powerline glyphs.
//   down: "\" edge, filled with fromColor, the segment on its left (◣, U+E0B8)
//   up:   "/" edge, filled with toColor, the segment on its right (◢, U+E0BA)
// Drawn as a large rotated rectangle clipped to the box: unlike a Shape path,
// it always covers the full box with no gaps at the corners.
Item {
    id: root

    property bool down: true
    property color fromColor: "transparent"
    property color toColor: "transparent"
    readonly property real angle: Math.atan2(width, height) * 180 / Math.PI

    implicitWidth: 15
    implicitHeight: Style.barHeight
    clip: true
    // "up" is "down" mirrored, with the two colors swapped.
    transform: Scale {
        xScale: root.down ? 1 : -1
        origin.x: root.width / 2
    }

    Rectangle {
        anchors.fill: parent
        color: root.down ? root.toColor : root.fromColor
    }
    // Its right edge is pivoted around the top-left corner onto the diagonal.
    Rectangle {
        x: -width
        y: -root.height
        width: root.width * 4
        height: root.height * 3
        antialiasing: true
        color: root.down ? root.fromColor : root.toColor
        transform: Rotation {
            origin.x: root.width * 4
            origin.y: root.height
            angle: -root.angle
        }
    }
}
