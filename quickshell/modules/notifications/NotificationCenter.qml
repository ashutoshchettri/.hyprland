import QtQuick
import QtQuick.Layouts
import qs.components

// Slides in from the right frame, full height: notification history. Opened by the bell in the
// bar or by dragging the right edge (Frame.qml).
DropPanel {
    origin: Item.TopRight

    NotificationsCard {
        Layout.preferredWidth: 520
        Layout.fillHeight: true
    }
}
