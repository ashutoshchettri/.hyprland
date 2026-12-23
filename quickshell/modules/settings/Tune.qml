import QtQuick
import QtQuick.Layouts
import qs.components

// One slider row: `from`..`to` mapped onto 0..1, the value shown under the label.
Line {
    id: tune
    property real from: 0
    property real to: 1
    property real current: 0
    property string unit: ""
    property int decimals: 0
    signal picked(real value)
    hint: `${current.toFixed(decimals)}${unit}`
    Slider {
        Layout.preferredWidth: 220
        implicitHeight: 32
        label: tune.label
        value: (tune.current - tune.from) / (tune.to - tune.from)
        onMoved: v => tune.picked(tune.from + v * (tune.to - tune.from))
    }
}
