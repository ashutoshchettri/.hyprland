import QtQuick
import qs.services

Rectangle {
    id: root

    property string icon
    property string label
    property bool active: false
    property int size: 40
    property color fg: active ? Colors.textOnPrimary : Colors.text
    signal clicked

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    color: active ? Colors.primary : mouse.containsMouse ? Colors.alpha(Colors.text, 0.08) : "transparent"
    Behavior on color { CAnim {} }

    Accessible.role: Accessible.Button
    Accessible.name: label || icon
    Accessible.onPressAction: root.clicked()

    Icon {
        anchors.centerIn: parent
        text: root.icon
        color: root.fg
        font.pixelSize: Math.round(root.size * 0.5)
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
