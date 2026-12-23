import QtQuick
import qs.services

// Material 3 Expressive slider: a thick track split at the value, a gap, and a
// pill handle. `value` is 0..1; emits moved() and leaves storing the value to the caller.
Item {
    id: root

    property real value: 0
    property string icon
    property string label
    signal moved(real value)

    function clamp(v) {
        return Math.max(0, Math.min(1, v));
    }

    // Active part ends at activeW, then a 4 px gap, the 4 px handle, another gap.
    readonly property real activeW: Math.max(height, Math.round(width * clamp(value)) - 10)

    implicitHeight: 48
    Accessible.role: Accessible.Slider
    Accessible.name: label

    // Active part: from the left edge to just before the handle.
    Rectangle {
        width: root.activeW
        height: parent.height - 8
        y: 4
        radius: Style.shapeM
        topRightRadius: Style.shapeXS
        bottomRightRadius: Style.shapeXS
        color: Colors.primary
        Behavior on width {
            enabled: !area.pressed
            Anim { duration: Style.animFast }
        }
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            x: 12
            text: root.icon
            color: Colors.textOnPrimary
        }
    }
    // Inactive part: after the handle to the right edge.
    Rectangle {
        x: root.activeW + 12
        width: Math.max(0, root.width - x)
        height: parent.height - 8
        y: 4
        radius: Style.shapeM
        topLeftRadius: Style.shapeXS
        bottomLeftRadius: Style.shapeXS
        color: Colors.secondaryContainer
        visible: width > 0
        Behavior on x {
            enabled: !area.pressed
            Anim { duration: Style.animFast }
        }
    }
    // Handle.
    Rectangle {
        x: root.activeW + 4
        anchors.verticalCenter: parent.verticalCenter
        width: area.pressed ? 2 : 4
        height: root.height
        radius: width / 2
        color: Colors.primary
    }
    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: e => root.moved(root.clamp(e.x / width))
        onPositionChanged: e => {
            if (pressed)
                root.moved(root.clamp(e.x / width));
        }
        onWheel: e => root.moved(root.clamp(root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05)))
    }
}
