import QtQuick
import QtQuick.Layouts
import qs.services

// A group of settings rows: Material grouped list, each row rounds itself by position.
Rectangle {
    default property alias rows: column.data

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight
    color: "transparent"

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 2
    }
}
