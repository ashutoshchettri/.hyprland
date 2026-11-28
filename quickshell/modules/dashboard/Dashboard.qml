import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// Opened from the clock: calendar, media, quick controls, notifications.
DropPanel {
    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: 6

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }
        ColumnLayout {
            spacing: 0
            StyledText {
                readonly property int hour: clock.date.getHours()
                text: `${hour < 5 ? "Good night" : hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening"}, ${Quickshell.env("USER")}`
                font.pixelSize: 22
                font.weight: Font.Bold
            }
            StyledText {
                text: Qt.formatDate(clock.date, "dddd, d MMMM yyyy")
                color: Colors.textVariant
            }
        }
    }

    RowLayout {
        spacing: 12
        CalendarCard { Layout.fillHeight: true }
        MediaCard { Layout.fillHeight: true }
        ControlsCard { Layout.fillHeight: true }
    }

    NotificationsCard { Layout.fillWidth: true }
}
