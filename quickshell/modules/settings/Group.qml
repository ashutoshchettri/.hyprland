import QtQuick
import QtQuick.Layouts
import qs.services

// A rounded group of settings rows (Material 3 Expressive grouped list).
Rectangle {
    default property alias rows: column.data

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight
    radius: Style.shapeXL
    color: Colors.surfaceContainerHigh

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0
    }
}
