pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool dnd: Settings.dnd
    onDndChanged: {
        Settings.dnd = dnd;
        if (!dnd)
            Settings.dndUntil = 0;
    }
    property var snoozed: ({}) // id -> ms since epoch to show it again
    signal received(Notification n)
    // Notifications currently shown as popups. Every notification also stays
    // in `history` until dismissed.
    property var popups: []
    readonly property var history: [...server.trackedNotifications.values].reverse().filter(n => !snoozed[n.id])
    // Notifications relayd mirrors from the paired phone: their icon is a PNG under
    // elara-link/img, or the generic "phone" (Quickshell reports it in `image`). relayd sets no other marker.
    readonly property int phoneCount: history.filter(n => kind(n) === "phone").length

    function kind(n) {
        if (n.image.includes("/elara-link/img/") || n.image === "image://icon/phone")
            return "phone";
        return n.hasInlineReply || /viber|telegram|signal|discord|slack|whatsapp|messages/i.test(n.appName) ? "messages" : "system";
    }
    function silenceFor(ms) {
        Settings.dndUntil = Date.now() + ms;
        dnd = true;
    }
    function toggleMute(app) {
        const muted = Settings.mutedApps;
        Settings.mutedApps = muted.includes(app) ? muted.filter(a => a !== app) : [...muted, app];
    }
    function snooze(n) {
        const s = Object.assign({}, snoozed);
        s[n.id] = Date.now() + 3600 * 1000;
        hidePopup(n);
        snoozed = s;
    }
    // Ends timed Do not disturb and snoozes; wall clock, so sleep doesn't stretch them.
    Timer {
        interval: 10000
        repeat: true
        running: Settings.dndUntil > 0 || Object.keys(root.snoozed).length > 0
        onTriggered: {
            const now = Date.now();
            if (Settings.dndUntil > 0 && now >= Settings.dndUntil)
                root.dnd = false;
            const due = Object.keys(root.snoozed).filter(id => root.snoozed[id] <= now);
            if (due.length === 0)
                return;
            const s = Object.assign({}, root.snoozed);
            due.forEach(id => delete s[id]);
            root.snoozed = s;
            root.popups = [...server.trackedNotifications.values.filter(n => due.includes(String(n.id))), ...root.popups];
        }
    }

    function hidePopup(n) {
        popups = popups.filter(p => p && p !== n);
    }
    function clearAll() {
        for (const n of [...history])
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
            if (n.urgency === NotificationUrgency.Critical || (!root.dnd && !Settings.mutedApps.includes(n.appName)))
                root.popups = [n, ...root.popups];
            root.received(n);
        }
    }
}
