import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.services

// One notification. Used by the popups and the dashboard history.
// The notification object can be destroyed while a remove transition still
// runs, so every read goes through `?.`.
Rectangle {
    id: root

    required property Notification modelData
    readonly property Notification n: modelData
    readonly property bool critical: n?.urgency === NotificationUrgency.Critical
    property bool hovered: hover.hovered
    property color fill: Colors.alpha(Colors.surfaceContainer, Style.cardAlpha)
    property bool showApp: true // off inside app groups, whose header already names the app
    property bool dismissable: true // off on the lock screen, where the card is read-only
    signal activated

    readonly property string iconSource: {
        const img = n?.image ?? "";
        if (img)
            return img;
        const ic = n?.appIcon ?? "";
        if (ic.startsWith("/") || ic.startsWith("file://"))
            return ic;
        return ic ? Quickshell.iconPath(ic, true) : "";
    }

    implicitHeight: body.implicitHeight + Style.padding * 2
    radius: Style.radius
    color: fill
    border.width: critical ? 1 : 0
    border.color: Colors.error

    HoverHandler { id: hover }
    TapHandler {
        onTapped: {
            const def = [...(root.n?.actions ?? [])].find(a => a.identifier === "default");
            if (def)
                def.invoke();
            root.activated();
        }
    }

    RowLayout {
        id: body
        anchors.fill: parent
        anchors.margins: Style.padding
        spacing: 12

        Rectangle {
            Layout.alignment: Qt.AlignTop
            implicitWidth: 48
            implicitHeight: 48
            radius: 24 // circular avatar
            // Icons stand on their own; only the fallback bell gets a tile.
            color: root.iconSource !== "" ? "transparent" : Colors.primaryContainer

            IconImage {
                anchors.fill: parent
                source: root.iconSource
                visible: root.iconSource !== ""
            }
            Icon {
                anchors.centerIn: parent
                visible: root.iconSource === ""
                text: "notifications"
                color: Colors.textOnPrimaryContainer
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                visible: root.showApp
                StyledText {
                    Layout.fillWidth: true
                    text: root.n?.appName ?? ""
                    color: Colors.textVariant
                    font.pixelSize: Style.px(14)
                    elide: Text.ElideRight
                }
                IconButton {
                    visible: root.dismissable
                    size: 28
                    icon: "close"
                    label: "Dismiss"
                    onClicked: root.n?.dismiss()
                }
            }
            StyledText {
                Layout.fillWidth: true
                Layout.rightMargin: root.showApp ? 0 : 32 // clear of the corner dismiss button
                text: root.n?.summary ?? ""
                font.weight: Font.Medium
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.n?.body ?? ""
                textFormat: Text.PlainText
                color: Colors.textVariant
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
            }
            RowLayout {
                Layout.topMargin: 6
                visible: actionRepeater.count > 0
                spacing: 6
                Repeater {
                    id: actionRepeater
                    model: [...(root.n?.actions ?? [])].filter(a => a.identifier !== "default")
                    delegate: Rectangle {
                        required property NotificationAction modelData
                        implicitHeight: 35
                        implicitWidth: actionLabel.implicitWidth + 24
                        radius: Style.radius
                        color: actionMouse.containsMouse ? Colors.primary : Colors.secondaryContainer
                        Behavior on color { CAnim {} }
                        StyledText {
                            id: actionLabel
                            anchors.centerIn: parent
                            text: parent.modelData.text
                            font.pixelSize: Style.px(15)
                            color: actionMouse.containsMouse ? Colors.textOnPrimary : Colors.textOnSecondaryContainer
                        }
                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: parent.modelData.invoke()
                        }
                    }
                }
            }
            // Inline reply, for apps that offer it (chat apps, KDE Connect).
            Rectangle {
                Layout.fillWidth: true
                Layout.topMargin: 6
                visible: root.n?.hasInlineReply ?? false
                implicitHeight: 38
                radius: height / 2
                color: Colors.alpha(Colors.surfaceContainerHighest, 1)
                border.width: reply.activeFocus ? 1 : 0
                border.color: Colors.primary

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 4
                    spacing: 6
                    TextInput {
                        id: reply
                        Layout.fillWidth: true
                        color: Colors.text
                        font.family: Style.font
                        font.pixelSize: Style.px(14)
                        clip: true
                        Accessible.role: Accessible.EditableText
                        Accessible.name: "Reply"
                        function send() {
                            if (text === "" || !root.n)
                                return;
                            root.n.sendInlineReply(text);
                            text = "";
                        }
                        onAccepted: send()
                        StyledText {
                            anchors.fill: parent
                            visible: reply.text === ""
                            text: root.n?.inlineReplyPlaceholder || "Reply"
                            color: Colors.outline
                            font.pixelSize: Style.px(14)
                        }
                    }
                    IconButton {
                        size: 30
                        icon: "send"
                        label: "Send reply"
                        active: reply.text !== ""
                        onClicked: reply.send()
                    }
                }
            }
        }
    }

    IconButton {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 10
        visible: !root.showApp && root.dismissable
        size: 28
        icon: "close"
        label: "Dismiss"
        onClicked: root.n?.dismiss()
    }
}
