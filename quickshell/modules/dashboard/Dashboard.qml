import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Opened from the island. Top: profile and weather. Bottom: clock and media.
DropPanel {
    id: root

    onOpenChanged: if (open)
        Weather.refresh()

    GridLayout {
        columns: 2
        rowSpacing: 12
        columnSpacing: 12

        ProfileCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 300
        }
        WeatherCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 380
        }
        ClockCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 300
        }
        MediaCard {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 380
        }
    }
}
