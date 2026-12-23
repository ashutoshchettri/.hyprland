import QtQuick
import QtQuick.Layouts
import qs.services

// Material button: tonal by default, primary when filled. Icon, label or both.
Rectangle {
    id: root

    property string icon
    property string text
    property string label // accessible name for icon-only buttons
    property bool filled: false
    readonly property color ink: filled ? Colors.textOnPrimary : Colors.textOnSecondaryContainer
    signal clicked

    implicitWidth: Math.max(56, row.implicitWidth + 32)
    implicitHeight: 40
    radius: height / 2
    color: filled ? Colors.primary : Colors.secondaryContainer
    opacity: enabled ? 1 : 0.5
    Accessible.role: Accessible.Button
    Accessible.name: text || label
    Accessible.onPressAction: root.clicked()

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.ink
        opacity: mouse.pressed ? Style.statePress : mouse.containsMouse ? Style.stateHover : 0
        Behavior on opacity { Anim { duration: Style.animFast; easing.bezierCurve: Style.effects } }
    }
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Icon {
            visible: root.icon !== ""
            text: root.icon
            color: root.ink
        }
        StyledText {
            visible: root.text !== ""
            text: root.text
            font.pixelSize: Style.textBody
            font.weight: Font.Medium
            color: root.ink
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
