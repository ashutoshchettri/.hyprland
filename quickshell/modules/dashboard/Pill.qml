import QtQuick
import QtQuick.Layouts

// Rounded chip for the dashboard's profile and weather; children go in a row.
Rectangle {
    default property alias content: row.data
    implicitWidth: row.implicitWidth + 24
    implicitHeight: 44
    radius: height / 2
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 10
    }
}
