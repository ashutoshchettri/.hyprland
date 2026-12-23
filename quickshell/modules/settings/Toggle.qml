import QtQuick
import qs.services
import qs.components

// An on/off mango option (0 or 1).
Line {
    id: root
    required property string key
    property int fallback: 1
    readonly property bool on: Number(Desktop.get(key, fallback)) === 1
    M3Switch {
        checked: root.on
        onToggled: Desktop.set({ [root.key]: root.on ? 0 : 1 })
    }
}
