import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// One pill on the bar. Translucent by default (Hyprland blurs behind it); text
// stays solid. Interactive pills light up on hover.
Rectangle {
    id: root

    default property alias content: row.data
    property int leftPad: 12
    property int rightPad: 12
    property alias spacing: row.spacing
    property bool interactive: false
    property bool round: false // icon-only: a circle with the glyph centered
    signal clicked(var mouse)
    signal wheel(var wheel)

    // Whole pixels, so pill edges stay crisp.
    implicitWidth: round ? implicitHeight : Math.ceil(row.implicitWidth) + leftPad + rightPad
    implicitHeight: Style.barHeight
    radius: height / 2
    color: Colors.alpha(Colors.surface, Style.panelAlpha)

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: Colors.text
        opacity: root.interactive && mouse.containsMouse ? 0.08 : 0
        Behavior on opacity { Anim { duration: Style.animFast } }
    }
    RowLayout {
        id: row
        x: root.round ? Math.round((root.width - width) / 2) : root.leftPad
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: e => root.clicked(e)
        onWheel: e => root.wheel(e)
    }
}
