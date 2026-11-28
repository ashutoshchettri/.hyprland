import QtQuick
import QtQuick.Layouts
import qs.services

// One bar segment (a waybar "module"): flat block of color, 9 px side padding.
Rectangle {
    id: root

    default property alias content: row.data
    property int leftPad: 9
    property int rightPad: 9
    property alias spacing: row.spacing
    property bool interactive: false
    signal clicked(var mouse)
    signal wheel(var wheel)

    // Whole pixels, so neighbouring segments never leave an anti-aliased seam.
    implicitWidth: Math.ceil(row.implicitWidth) + leftPad + rightPad
    implicitHeight: Style.barHeight

    RowLayout {
        id: row
        x: root.leftPad
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }
    MouseArea {
        anchors.fill: parent
        enabled: root.interactive
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: e => root.clicked(e)
        onWheel: e => root.wheel(e)
    }
}
