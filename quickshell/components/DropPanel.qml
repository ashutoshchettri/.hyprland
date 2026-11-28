import QtQuick
import QtQuick.Layouts
import qs.services

// Floating card that fades and scales in under the bar. Children go into a
// ColumnLayout; Escape closes every drawer.
Item {
    id: root

    property bool open: false
    property int origin: Item.Top
    property alias spacing: column.spacing
    default property alias content: column.data
    readonly property Item panel: panelRect

    implicitWidth: panelRect.width
    implicitHeight: panelRect.height

    onOpenChanged: if (open)
        panelRect.forceActiveFocus()

    Rectangle {
        id: panelRect

        width: column.implicitWidth + Style.padding * 2
        height: column.implicitHeight + Style.padding * 2
        visible: opacity > 0
        opacity: root.open ? Style.panelOpacity : 0
        scale: root.open ? 1 : 0.95
        // Flatten cards onto the panel first so the translucency is uniform.
        layer.enabled: true
        layer.smooth: true
        transformOrigin: root.origin
        color: Colors.surface
        radius: Style.radius
        border.width: 1
        border.color: Colors.surfaceContainerHighest
        Behavior on opacity { Anim { duration: Style.animFast } }
        Behavior on scale { Anim {} }

        Keys.onEscapePressed: Visibility.closeAll()

        ColumnLayout {
            id: column
            anchors.centerIn: parent
            spacing: 12
        }
    }
}
