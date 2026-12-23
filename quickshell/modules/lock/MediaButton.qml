import QtQuick
import qs.services
import qs.components

// A wide pill media control: an IconButton with a filled background.
IconButton {
    id: button
    size: 60
    implicitWidth: 80

    Rectangle {
        z: -1
        anchors.fill: parent
        radius: height / 2
        color: button.active ? "transparent" : Colors.surfaceContainerHigh
    }
}
