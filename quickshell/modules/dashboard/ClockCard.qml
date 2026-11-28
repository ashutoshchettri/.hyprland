import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// Clock stacked vertically: hours over minutes, then AM/PM, day and date.
Card {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    // "hh" is only 12-hour when AP is in the same format string, so format once and split.
    readonly property var parts: Qt.formatDateTime(clock.date, "hh mm AP").split(" ")

    Item { Layout.fillHeight: true }
    StyledText {
        Layout.alignment: Qt.AlignHCenter
        text: root.parts[0]
        font.pixelSize: 72
        font.weight: Font.Bold
        lineHeight: 0.85
    }
    StyledText {
        Layout.alignment: Qt.AlignHCenter
        text: root.parts[1]
        font.pixelSize: 72
        font.weight: Font.Bold
        lineHeight: 0.85
        color: Colors.primary
    }
    StyledText {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 6
        text: `${root.parts[2] ?? ""}  ·  ${Qt.formatDate(clock.date, "dddd")}`
        font.pixelSize: 15
        font.weight: Font.DemiBold
        color: Colors.primary
    }
    StyledText {
        Layout.alignment: Qt.AlignHCenter
        text: Qt.formatDate(clock.date, "d MMMM yyyy")
        color: Colors.textVariant
    }
    Item { Layout.fillHeight: true }
}
