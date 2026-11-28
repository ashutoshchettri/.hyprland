import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// Current conditions: icon, temperature, description and a few details.
Card {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }
    readonly property bool night: clock.date.getHours() < 6 || clock.date.getHours() >= 18

    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: Weather.ready
        spacing: 16

        Icon {
            Layout.leftMargin: 4
            text: Weather.icon(Weather.code, root.night)
            font.pixelSize: 56
            color: Colors.primary
        }
        ColumnLayout {
            spacing: 0
            StyledText {
                text: `${Weather.temp}°`
                font.pixelSize: 40
                font.weight: Font.Bold
            }
            StyledText {
                text: Weather.desc
                color: Colors.textVariant
            }
        }
        Item { Layout.fillWidth: true }
        ColumnLayout {
            Layout.rightMargin: 4
            spacing: 4
            StyledText {
                Layout.alignment: Qt.AlignRight
                text: `󰍎 ${Weather.area}`
                font.pixelSize: 13
                color: Colors.textVariant
            }
            StyledText {
                Layout.alignment: Qt.AlignRight
                text: `↑ ${Weather.high}°  ↓ ${Weather.low}°`
                font.pixelSize: 13
            }
            StyledText {
                Layout.alignment: Qt.AlignRight
                text: `Feels ${Weather.feels}°  ·  󰖎 ${Weather.humidity}%`
                font.pixelSize: 13
                color: Colors.textVariant
            }
            StyledText {
                Layout.alignment: Qt.AlignRight
                text: `󰖝 ${Weather.wind} km/h`
                font.pixelSize: 13
                color: Colors.textVariant
            }
        }
    }

    StyledText {
        Layout.alignment: Qt.AlignCenter
        Layout.fillHeight: true
        visible: !Weather.ready
        verticalAlignment: Text.AlignVCenter
        text: Weather.failed ? "Weather unavailable" : "Loading weather…"
        color: Colors.textVariant
    }
}
