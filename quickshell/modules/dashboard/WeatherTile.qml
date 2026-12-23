import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Now: big temperature beside its icon, then high/low, humidity and wind chips,
// then the next six 3-hour slots as equal pills, the nearest one filled.
Tile {
    id: root

    required property int hour // current hour, for the day or night icon
    readonly property color onTint: Colors.textOnPrimaryContainer

    function night(h) {
        return h < 6 || h >= 18;
    }

    color: Colors.primaryContainer
    ink: onTint
    icon: "location_on"
    heading: Weather.area || "Weather"

    RowLayout {
        Layout.fillWidth: true
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            StyledText {
                text: Weather.ready ? `${Weather.temp}°` : Weather.failed ? "Unavailable" : "Loading…"
                font.pixelSize: Style.px(Weather.ready ? 64 : 28)
                color: root.onTint
            }
            StyledText {
                Layout.fillWidth: true
                visible: Weather.ready
                text: `${Weather.desc} · feels like ${Weather.feels}°`
                textFormat: Text.PlainText
                font.pixelSize: Style.textBody
                color: root.onTint
                elide: Text.ElideRight
            }
        }
        Icon {
            text: Weather.ready ? Weather.icon(Weather.code, root.night(root.hour)) : "cloud"
            font.pixelSize: Style.px(80)
            color: Colors.primary
        }
    }

    Row {
        visible: Weather.ready
        spacing: 6
        Repeater {
            model: [
                { icon: "thermostat", text: `${Weather.high}° / ${Weather.low}°` },
                { icon: "water_drop", text: `${Weather.humidity}%` },
                { icon: "air", text: `${Weather.wind} km/h` }
            ]
            delegate: Rectangle {
                id: chip
                required property var modelData
                implicitWidth: chipRow.implicitWidth + 20
                implicitHeight: 28
                radius: Style.shapeS
                color: Colors.alpha(root.onTint, 0.1)
                Row {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 6
                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: chip.modelData.icon
                        font.pixelSize: Style.px(16)
                        color: root.onTint
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: chip.modelData.text
                        font.pixelSize: Style.textLabel
                        color: root.onTint
                    }
                }
            }
        }
    }

    Item { Layout.fillHeight: true }

    Row {
        id: hours
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: Weather.ready ? Weather.hourly : []
            delegate: Rectangle {
                id: slot
                required property var modelData
                required property int index
                readonly property color ink: index === 0 ? Colors.textOnPrimary : root.onTint
                width: (hours.width - 5 * hours.spacing) / 6
                height: 92
                radius: width / 2
                color: index === 0 ? Colors.primary : Colors.alpha(root.onTint, 0.1)
                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: `${slot.modelData.hour % 12 || 12} ${slot.modelData.hour < 12 ? "AM" : "PM"}`
                        font.pixelSize: Style.textLabel
                        color: slot.ink
                    }
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Weather.icon(slot.modelData.code, root.night(slot.modelData.hour))
                        color: slot.ink
                    }
                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: `${slot.modelData.temp}°`
                        font.pixelSize: Style.textBody
                        color: slot.ink
                    }
                }
            }
        }
    }
}
