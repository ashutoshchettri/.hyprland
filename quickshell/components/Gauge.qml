import QtQuick
import QtQuick.Layouts
import qs.services

// A dashboard tile holding one ring gauge and a note under it.
Tile {
    id: gauge

    property real value
    property string note

    Ring {
        Layout.alignment: Qt.AlignHCenter
        value: gauge.value
        label: `${Math.round(gauge.value * 100)}%`
    }
    StyledText {
        Layout.alignment: Qt.AlignHCenter
        text: gauge.note
        font.pixelSize: Style.textLabel
        color: Colors.textVariant
    }
}
