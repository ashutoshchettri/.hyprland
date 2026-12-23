import QtQuick
import qs.services

// Vertical bars, one per value in 0..1.
Row {
    id: bars
    property var values: []
    property int slots: values.length
    spacing: 4
    Repeater {
        model: bars.slots
        delegate: Item {
            id: bar
            required property int index
            width: (bars.width - (bars.slots - 1) * bars.spacing) / bars.slots
            height: bars.height
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: Math.max(4, parent.height * Math.min(1, bars.values[bar.index] ?? 0))
                radius: Math.min(4, width / 2)
                color: Colors.primary
            }
        }
    }
}
