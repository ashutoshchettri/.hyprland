import QtQuick
import qs.services

// Thick M3-style slider. `value` is 0..1; emits moved() and leaves storing the value to the caller.
Item {
    id: root

    property real value: 0
    property string icon
    property string label
    signal moved(real value)

    function clamp(v) {
        return Math.max(0, Math.min(1, v));
    }

    implicitHeight: 45
    Accessible.role: Accessible.Slider
    Accessible.name: label

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Colors.surfaceContainerHighest

        Rectangle {
            height: parent.height
            width: Math.max(height, track.width * root.clamp(root.value))
            radius: height / 2
            color: Colors.primary
            Behavior on width {
                enabled: !area.pressed
                Anim { duration: Style.animFast }
            }
        }
    }
    Icon {
        anchors.verticalCenter: parent.verticalCenter
        x: (root.height - width) / 2
        text: root.icon
        color: Colors.textOnPrimary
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
