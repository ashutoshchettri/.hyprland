import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// The drawer is the surface: no card of its own, just a title row and the notification cards.
Card {
    id: root

    property string filter: "all"
    readonly property var shown: Notifs.history.filter(n => filter === "all" || Notifs.kind(n) === filter)

    color: "transparent"
    spacing: 12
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
        PillButton {
            visible: Notifs.history.length > 0
            text: "Clear all"
            onClicked: clearAnim.start()
        }
    }

    // Filter chips.
    RowLayout {
        spacing: 8
        Repeater {
            model: [["all", "All"], ["messages", "Messages"], ["system", "System"], ["phone", "Phone"]]
            delegate: Rectangle {
                id: chip
                required property var modelData
                readonly property bool on: root.filter === modelData[0]
                implicitHeight: 32
                implicitWidth: chipRow.implicitWidth + 24
                radius: Style.shapeS
                color: on ? Colors.secondaryContainer : "transparent"
                border.width: on ? 0 : 1
                border.color: Colors.outline
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData[1]
                Accessible.checked: on
                RowLayout {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 6
                    Icon {
                        visible: chip.on
                        text: "check"
                        font.pixelSize: Style.px(16)
                        color: Colors.textOnSecondaryContainer
                    }
                    StyledText {
                        text: chip.modelData[1]
                        font.pixelSize: Style.px(13)
                        font.weight: Font.Medium
                        color: chip.on ? Colors.textOnSecondaryContainer : Colors.text
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.filter = chip.modelData[0]
                }
            }
        }
    }

    // Do not disturb: a switch that shows the state, and shortcuts that say how long.
    Tile {
        Layout.fillWidth: true
        Layout.fillHeight: false
        color: Notifs.dnd ? Colors.primaryContainer : Colors.surfaceContainerHigh

        RowLayout {
            spacing: 12
            Icon {
                text: Notifs.dnd ? "notifications_off" : "notifications_active"
                color: Notifs.dnd ? Colors.textOnPrimaryContainer : Colors.textVariant
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                StyledText {
                    text: "Do not disturb"
                    font.pixelSize: Style.textBody
                    font.weight: Font.Medium
                    color: Notifs.dnd ? Colors.textOnPrimaryContainer : Colors.text
                }
                StyledText {
                    Layout.fillWidth: true
                    text: !Notifs.dnd ? "Off: popups are shown"
                        : Settings.dndUntil > 0 ? `On until ${Qt.formatTime(new Date(Settings.dndUntil), "h:mm AP")}: popups are hidden`
                        : "On until you turn it off: popups are hidden"
                    font.pixelSize: Style.textLabel
                    color: Notifs.dnd ? Colors.textOnPrimaryContainer : Colors.textVariant
                    wrapMode: Text.Wrap
                }
            }
            M3Switch {
                checked: Notifs.dnd
                onToggled: Notifs.dnd = !Notifs.dnd
                Accessible.name: "Do not disturb"
            }
        }
        RowLayout {
            visible: !Notifs.dnd
            spacing: 8
            PillButton {
                text: "Silence for 1 hour"
                onClicked: Notifs.silenceFor(3600 * 1000)
            }
            PillButton {
                text: "Silence until 7 AM"
                onClicked: {
                    const end = new Date();
                    if (end.getHours() >= 7)
                        end.setDate(end.getDate() + 1);
                    end.setHours(7, 0, 0, 0);
                    Notifs.silenceFor(end.getTime() - Date.now());
                }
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
        readonly property bool wanted: root.shown.length === 0
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: wanted
        ColumnLayout {
            anchors.centerIn: parent
            spacing: 14
            // Empty-state badge (DESIGN.md §4).
            Badge {
                Layout.alignment: Qt.AlignHCenter
                implicitHeight: 80
                color: Colors.primaryContainer
                Icon {
                    anchors.centerIn: parent
                    text: "notifications"
                    color: Colors.textOnPrimaryContainer
                    font.pixelSize: Style.px(40)
                }
            }
            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: root.filter === "all" ? "All caught up" : "Nothing here"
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
            for (const n of root.shown) {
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
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                spacing: 8
                StyledText {
                    text: Settings.mutedApps.includes(group.modelData.app) ? `${group.modelData.app} · muted` : group.modelData.app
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
                    icon: group.open ? "expand_less" : "expand_more"
                    label: group.open ? "Collapse" : `Show all ${group.count}`
                    onClicked: {
                        const e = Object.assign({}, list.expanded);
                        e[group.modelData.app] = !group.open;
                        list.expanded = e;
                    }
                }
                IconButton {
                    size: 28
                    icon: "close"
                    label: `Dismiss all from ${group.modelData.app}`
                    onClicked: [...group.modelData.items].forEach(n => n?.dismiss())
                }
            }
            Repeater {
                model: group.open ? group.modelData.items : group.modelData.items.slice(0, 1)
                delegate: NotifCard {
                    required property int index
                    readonly property int outer: Math.round(20 * Settings.radiusScale)
                    Layout.fillWidth: true
                    fill: Colors.surfaceContainerHigh
                    showApp: false
                    snoozable: true
                    topRadius: index === 0 ? outer : Style.shapeXS
                    bottomRadius: index === (group.open ? group.count : 1) - 1 ? outer : Style.shapeXS
                    onHeld: Notifs.toggleMute(group.modelData.app)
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

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        visible: root.shown.length > 0
        text: "Hold a notification to mute or unmute its app"
        font.pixelSize: Style.textLabel
        color: Colors.textVariant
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
