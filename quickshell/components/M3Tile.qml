import QtQuick
import QtQuick.Layouts
import qs.services

// Material 3 Expressive toggle tile: a full pill when off that morphs
// into a rounded square when on. Icon, title and status.
Rectangle {
    id: root

    property string icon
    property string label
    property string status
    property bool on: false
    property bool interactive: true
    signal clicked
    signal wheel(var wheel)

    Layout.fillWidth: true
    implicitHeight: 64
    radius: on ? Math.round(20 * Settings.radiusScale) : height / 2
    color: on ? Colors.primary : Colors.surfaceContainerHigh
    opacity: enabled ? 1 : 0.5
    Behavior on radius {
        NumberAnimation { duration: Style.anim; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.spring }
    }
    Behavior on color { CAnim {} }
    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.checked: on

    // State layer: hover and press.
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.on ? Colors.textOnPrimary : Colors.text
        opacity: area.pressed ? Style.statePress : area.containsMouse && root.interactive ? Style.stateHover : 0
        Behavior on opacity { Anim { duration: Style.animFast } }
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        spacing: 14
        Icon {
            text: root.icon
            font.pixelSize: Style.px(24)
            color: root.on ? Colors.textOnPrimary : Colors.textVariant
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            StyledText {
                Layout.fillWidth: true
                text: root.label
                font.pixelSize: Style.textBody + 1
                color: root.on ? Colors.textOnPrimary : Colors.text
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                visible: root.status !== ""
                text: root.status
                font.pixelSize: Style.textLabel
                color: root.on ? Colors.alpha(Colors.textOnPrimary, 0.8) : Colors.textVariant
                elide: Text.ElideRight
            }
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
        onWheel: e => root.wheel(e)
    }
}
