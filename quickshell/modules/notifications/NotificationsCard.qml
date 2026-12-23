import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// The drawer is the surface: no card of its own, just a title row and the notification cards.
Card {
    color: "transparent"
    spacing: 16
    RowLayout {
        Layout.fillWidth: true
        ColumnLayout {
            spacing: 0
            StyledText {
                text: "Notifications"
                font.pixelSize: Style.px(24)
            }
            StyledText {
                text: Notifs.history.length > 0 ? `${Notifs.history.length} new` : "Nothing new"
                font.pixelSize: Style.px(14)
                color: Colors.textVariant
            }
        }
        Item { Layout.fillWidth: true }
        Rectangle {
            visible: Notifs.history.length > 0
            implicitHeight: 35
            implicitWidth: clearLabel.implicitWidth + 24
            radius: Style.radius
            color: clearMouse.containsMouse ? Colors.primary : Colors.secondaryContainer // M3 tonal button
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: "Clear all notifications"
            StyledText {
                id: clearLabel
                anchors.centerIn: parent
                text: "Clear all"
                font.pixelSize: Style.px(15)
                color: clearMouse.containsMouse ? Colors.textOnPrimary : Colors.textOnSecondaryContainer
            }
            MouseArea {
                id: clearMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: clearAnim.start()
            }
        }
    }

    // The empty state grows while the list collapses (and back), so the card height
    // moves in one direction only. Spacing 0: an item hiding must not change the gaps.
    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 0

    Item {
        readonly property bool wanted: Notifs.history.length === 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: wanted
        ColumnLayout {
            anchors.centerIn: parent
            spacing: 14
            // Empty-state badge (DESIGN.md §4).
            SoftOctagon {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 112
                implicitHeight: 112
                color: Colors.primaryContainer
                Icon {
                    anchors.centerIn: parent
                    text: "󰂚"
                    color: Colors.textOnPrimaryContainer
                    font.pixelSize: Style.px(40)
                }
            }
            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: "All caught up"
                font.pixelSize: Style.px(20)
            }
            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: "New notifications show up here"
                color: Colors.textVariant
            }
        }
    }

    ListView {
        id: list

        // One entry per app, newest group first; Notifs.history is newest first.
        readonly property var groups: {
            const order = [];
            const byApp = {};
            for (const n of Notifs.history) {
                const app = n?.appName || "Other";
                if (!byApp[app]) {
                    byApp[app] = [];
                    order.push(app);
                }
                byApp[app].push(n);
            }
            return order.map(app => ({ app, items: byApp[app] }));
        }
        property var expanded: ({}) // app -> bool
        property real out: 0 // 0 -> 1 while "Clear all" slides the cards away

        Layout.fillWidth: true
        Layout.fillHeight: true // the panel is full height, so the list takes the rest
        opacity: 1 - out
        transform: Translate { x: list.out * 64 }
        visible: count > 0
        clip: true
        spacing: 12
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            values: list.groups
            // No objectProp: it reorders groups via endMoveRows, which segfaulted Quickshell
            // (and the lock screen with it). Expanded state lives in list.expanded, not the delegate.
        }
        delegate: ColumnLayout {
            id: group
            required property var modelData
            readonly property int count: modelData.items.length
            readonly property bool open: list.expanded[modelData.app] ?? false

            width: list.width
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                spacing: 8
                StyledText {
                    text: group.modelData.app
                    font.pixelSize: Style.px(14)
                    color: Colors.textVariant
                }
                Rectangle {
                    visible: group.count > 1
                    implicitHeight: 20
                    implicitWidth: countLabel.implicitWidth + 14
                    radius: Style.radius
                    color: Colors.alpha(Colors.primaryContainer, 0.8)
                    StyledText {
                        id: countLabel
                        anchors.centerIn: parent
                        text: group.count
                        font.pixelSize: Style.px(12)
                        color: Colors.textOnPrimaryContainer
                    }
                }
                Item { Layout.fillWidth: true }
                IconButton {
                    visible: group.count > 1
                    size: 28
                    icon: group.open ? "󰅃" : "󰅀"
                    label: group.open ? "Collapse" : `Show all ${group.count}`
                    onClicked: {
                        const e = Object.assign({}, list.expanded);
                        e[group.modelData.app] = !group.open;
                        list.expanded = e;
                    }
                }
                IconButton {
                    size: 28
                    icon: "󰅖"
                    label: `Dismiss all from ${group.modelData.app}`
                    onClicked: [...group.modelData.items].forEach(n => n?.dismiss())
                }
            }
            Repeater {
                model: group.open ? group.modelData.items : group.modelData.items.slice(0, 1)
                delegate: NotifCard {
                    Layout.fillWidth: true
                    fill: Colors.surfaceContainerHigh
                    showApp: false
                }
            }
            StyledText {
                Layout.leftMargin: 4
                visible: !group.open && group.count > 1
                text: `+${group.count - 1} more`
                font.pixelSize: Style.px(13)
                color: Colors.outline
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const e = Object.assign({}, list.expanded);
                        e[group.modelData.app] = true;
                        list.expanded = e;
                    }
                }
            }
        }
        add: Transition {
            Anim { property: "opacity"; from: 0; to: 1 }
        }
        displaced: Transition {
            Anim { property: "y" }
        }
    }

    }

    // Dismissing destroys the notifications, so there is nothing left for a
    // remove transition: fade and slide the cards out (accelerating, so they leave
    // instead of crawling off), then dismiss; the list height animates down on its own.
    SequentialAnimation {
        id: clearAnim
        Anim { target: list; property: "out"; to: 1; duration: 220; easing.bezierCurve: [0.3, 0, 0.8, 0.15, 1, 1] }
        ScriptAction { script: Notifs.clearAll() }
        PropertyAction { target: list; property: "out"; value: 0 }
    }
}
