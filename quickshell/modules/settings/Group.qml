import QtQuick
import QtQuick.Layouts
import qs.services

// A group of settings rows, flat on the page: no card behind lists (DESIGN.md §3).
Rectangle {
    default property alias rows: column.data

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight
    color: "transparent"

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0
    }
}
