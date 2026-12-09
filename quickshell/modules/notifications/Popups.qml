import QtQuick
import Quickshell
import qs.services
import qs.components

// Toasts under the bar, top-right. Hovering pauses the timeout; critical ones stay until dismissed.
Item {
    id: root

    property bool active: true
    readonly property Item panel: active ? list : null
    // Keyboard only while the pointer is on a toast or a reply is being typed: Hyprland gives
    // an on-demand layer the focus when it maps, which would steal it from the focused window.
    readonly property bool wantsKeys: hover.hovered || Window.activeFocusItem instanceof TextInput

    implicitWidth: list.width + 16
    implicitHeight: list.height + 8

    ListView {
        id: list
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 8
        anchors.rightMargin: 8
        width: 475
        height: contentHeight
        visible: root.active
        interactive: false
        spacing: 8
        HoverHandler { id: hover }
        model: ScriptModel {
            values: Notifs.popups
        }
        delegate: NotifCard {
            id: card
            width: list.width
            fill: Colors.surfaceContainerHigh // solid: a toast sits over windows, not over the blurred bar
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
