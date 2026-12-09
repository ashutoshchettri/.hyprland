import QtQuick
import QtQuick.Layouts
import qs.components

// Opened from the bell: notification history.
DropPanel {
    origin: Item.TopRight

    NotificationsCard {
        Layout.preferredWidth: 500
    }
}
