import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// Big clock with the date underneath.
Card {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // "hh" is only 12-hour when AP is in the same format string, so format once and split.
    readonly property var parts: Qt.formatDateTime(clock.date, "hh:mm AP").split(" ")

    implicitWidth: 260

    Item { Layout.fillHeight: true }

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: 6
        StyledText {
            text: root.parts[0]
            font.pixelSize: 64
            font.weight: Font.Bold
        }
        StyledText {
            Layout.alignment: Qt.AlignBottom
            Layout.bottomMargin: 12
            text: root.parts[1] ?? ""
            font.pixelSize: 18
            font.weight: Font.DemiBold
            color: Colors.primary
        }
    }
    StyledText {
        Layout.alignment: Qt.AlignHCenter
        text: Qt.formatDate(clock.date, "dddd")
        font.pixelSize: 18
        color: Colors.primary
    }
    StyledText {
        Layout.alignment: Qt.AlignHCenter
        text: Qt.formatDate(clock.date, "d MMMM yyyy")
        color: Colors.textVariant
    }

    Item { Layout.fillHeight: true }
}
