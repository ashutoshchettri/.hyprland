import QtQuick
import qs.services
import qs.components

// Selectable pill: filled with the secondary container when selected, outlined otherwise.
Rectangle {
    id: root

    property string text
    property bool selected: false
    signal clicked

    implicitHeight: 36
    implicitWidth: label.implicitWidth + 32
    radius: height / 2
    color: selected ? Colors.secondaryContainer : "transparent"
    border.width: selected ? 0 : 1
    border.color: Colors.outline
    Behavior on color { CAnim {} }
    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checked: selected

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: Colors.text
        opacity: area.pressed ? Style.statePress : area.containsMouse ? Style.stateHover : 0
    }
    StyledText {
        id: label
        anchors.centerIn: parent
        text: root.text
        font.pixelSize: Style.textBody
        color: root.selected ? Colors.textOnSecondaryContainer : Colors.text
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
