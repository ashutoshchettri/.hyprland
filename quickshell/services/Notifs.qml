pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool dnd: Settings.dnd
    onDndChanged: Settings.dnd = dnd
    signal received(Notification n)
    // Notifications currently shown as popups. Every notification also stays
    // in `history` until dismissed.
    property var popups: []
    readonly property var history: [...server.trackedNotifications.values].reverse()
    // Notifications relayd mirrors from the paired phone: their icon is a PNG under
    // elara-link/img, or the generic "phone" (Quickshell reports it in `image`). relayd sets no other marker.
    readonly property int phoneCount: history.filter(n => n.image.includes("/elara-link/img/") || n.image === "image://icon/phone").length

    function hidePopup(n) {
        popups = popups.filter(p => p && p !== n);
    }
    function clearAll() {
        for (const n of [...server.trackedNotifications.values])
            n.dismiss();
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        // Plain text only: markup bodies can embed remote <img> tags.
        bodyMarkupSupported: false
        actionsSupported: true
        inlineReplySupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            // blueman-applet connect/disconnect chatter: no popup, no history.
            if (n.appName.toLowerCase() === "blueman")
                return;
            n.tracked = true;
            n.closed.connect(() => root.hidePopup(n));
            if (!root.dnd || n.urgency === NotificationUrgency.Critical)
                root.popups = [n, ...root.popups];
            root.received(n);
        }
    }
}
