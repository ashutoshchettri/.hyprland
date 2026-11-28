import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray

RowLayout {
    spacing: 8

    Repeater {
        model: SystemTray.items
        delegate: MouseArea {
            id: item
            required property SystemTrayItem modelData

            implicitWidth: 14
            implicitHeight: 14
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: modelData.tooltipTitle || modelData.title || modelData.id

            onClicked: e => {
                if (e.button === Qt.LeftButton && !modelData.onlyMenu)
                    modelData.activate();
                else if (e.button === Qt.MiddleButton)
                    modelData.secondaryActivate();
                else if (modelData.hasMenu)
                    menu.open();
            }
            onWheel: e => modelData.scroll(e.angleDelta.y, false)

            IconImage {
                anchors.fill: parent
                source: item.modelData.icon
            }
            QsMenuAnchor {
                id: menu
                menu: item.modelData.menu
                anchor.item: item
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
            }
        }
    }
}
