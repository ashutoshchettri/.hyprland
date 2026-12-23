import QtQuick
import qs.services

// Material 3 switch: 52x32 track; the thumb grows and shows a check when on.
Rectangle {
    id: root

    property bool checked: false
    property color accent: Colors.primary // track when on; change on a colored card
    property color onAccent: Colors.textOnPrimary
    signal toggled

    implicitWidth: 52
    implicitHeight: 32
    radius: height / 2
    color: checked ? accent : Colors.surfaceContainerHighest
    border.width: checked ? 0 : 2
    border.color: Colors.outline
    Behavior on color { CAnim {} }
    Accessible.role: Accessible.CheckBox
    Accessible.checked: checked
    Accessible.onPressAction: root.toggled()

    Rectangle {
        id: thumb
        property int size: root.checked ? 24 : mouse.pressed ? 28 : 16
        x: root.checked ? root.width - width - 4 : (root.height - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        width: size
        height: size
        radius: size / 2
        color: root.checked ? root.onAccent : Colors.outline
        Behavior on size {
            NumberAnimation { duration: Style.animFast; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.spring }
        }
        Behavior on x {
            NumberAnimation { duration: Style.anim; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.spring }
        }
        Behavior on color { CAnim {} }
        Icon {
            anchors.centerIn: parent
            visible: root.checked
            text: "check"
            font.pixelSize: Style.px(14)
            color: root.accent
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
