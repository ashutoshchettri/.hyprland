import QtQuick
import QtQuick.Layouts
import qs.components

// Opened by dragging from the top-right screen edge (Drawers.qml): notification history.
DropPanel {
    origin: Item.TopRight

    NotificationsCard {
        Layout.preferredWidth: 500
    }
}
