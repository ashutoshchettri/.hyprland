import QtQuick
import QtQuick.Layouts
import qs.components

// Opened from the bell: notification history.
DropPanel {
    origin: Item.TopLeft

    NotificationsCard {
        Layout.preferredWidth: 400
    }
}
