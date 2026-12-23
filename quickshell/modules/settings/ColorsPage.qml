import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Settings > Colors: the palette is Elara's (Colors.qml), so only dark or light is a choice.
Page {
    heading: "Colors"

    Group {
        Line {
            label: "Dark theme"
            M3Switch {
                checked: Settings.dark
                onToggled: Settings.dark = !Settings.dark
            }
        }
    }

    // Live preview of the palette in use.
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 72
        radius: Style.shapeXL
        color: Colors.surfaceContainerHigh
        RowLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 8
            Repeater {
                model: [Colors.primary, Colors.primaryContainer, Colors.secondary, Colors.secondaryContainer, Colors.tertiary, Colors.error, Colors.surfaceContainerHighest]
                delegate: Rectangle {
                    required property color modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Style.shapeL
                    color: modelData
                }
            }
        }
    }
}
