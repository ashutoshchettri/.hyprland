import QtQuick
import Quickshell
import qs.services
import qs.components

// Toasts under the bar, top-right. Hovering pauses the timeout; critical ones stay until dismissed.
Item {
    id: root

    property bool active: true
    readonly property Item panel: active ? list : null

    implicitWidth: list.width + 16
    implicitHeight: list.height + 8

    ListView {
        id: list
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 8
        anchors.rightMargin: 8
        width: 380
        height: contentHeight
        visible: root.active
        interactive: false
        layer.enabled: true
        opacity: Style.panelOpacity
        spacing: 8
        model: ScriptModel {
            values: Notifs.popups
        }
        delegate: NotifCard {
            id: card
            width: list.width
            fill: Colors.surface
            border.width: 1
            border.color: critical ? Colors.error : Colors.surfaceContainerHighest
            onActivated: Notifs.hidePopup(n)

            Timer {
                interval: (card.n?.expireTimeout ?? 0) > 0 ? card.n.expireTimeout : 6000 // ms
                running: !card.critical && !card.hovered
                onTriggered: Notifs.hidePopup(card.n)
            }
        }
        add: Transition {
            Anim { property: "x"; from: list.width + 16; to: 0 }
            Anim { property: "opacity"; from: 0; to: 1 }
        }
        remove: Transition {
            Anim { property: "x"; to: list.width + 16 }
            Anim { property: "opacity"; to: 0 }
        }
        displaced: Transition {
            Anim { property: "y" }
        }
    }
}
