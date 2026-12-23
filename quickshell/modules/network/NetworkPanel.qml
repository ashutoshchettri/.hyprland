import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import qs.services
import qs.components

// Opened from the network icon: Wi-Fi switch and the list of nearby networks.
// Scans only while open. Secured networks that aren't saved ask for a password
// inline; it is handed to NetworkManager and cleared, never stored here.
DropPanel {
    origin: Item.TopRight
    id: root


    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wired: Networking.devices.values.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property var networks: (wifi?.networks.values ?? [])
        .filter(n => n.name)
        .sort((a, b) => b.connected - a.connected || b.signalStrength - a.signalStrength)
    property var asking: null // network waiting for a password
    property string failure: ""

    function icon(s) {
        return ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"][Math.min(4, Math.floor(s * 5))];
    }
    function reason(r) {
        return r === ConnectionFailReason.NoSecrets || r === ConnectionFailReason.WifiAuthTimeout ? "Wrong password" : "Couldn't connect";
    }
    function choose(n) {
        failure = "";
        if (n.connected)
            return;
        if (n.known || n.security === WifiSecurityType.Open) {
            asking = null;
            n.connect();
        } else {
            asking = n;
        }
    }

    // Scan while the list is visible.
    Binding {
        target: root.wifi
        property: "scannerEnabled"
        value: root.open
        when: root.wifi !== null
    }
    onOpenChanged: {
        asking = null;
        failure = "";
        if (open)
            Qt.callLater(list.positionViewAtBeginning); // after layout; the drawer is reused, so start at the connected network
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 425
        spacing: 10
        Icon {
            text: Networking.wifiEnabled ? "󰤨" : "󰤭"
            color: Colors.primary
            font.pixelSize: Style.px(22)
        }
        StyledText {
            Layout.fillWidth: true
            text: "Wi-Fi"
            font.pixelSize: Style.px(20)
        }
        // On/off switch
        Rectangle {
            implicitWidth: 55
            implicitHeight: 30
            radius: 15
            color: Networking.wifiEnabled ? Colors.primary : Colors.surfaceContainerHighest
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.CheckBox
            Accessible.name: "Wi-Fi"
            Accessible.checked: Networking.wifiEnabled
            Rectangle {
                width: 22
                height: 22
                radius: 11
                y: 4
                x: Networking.wifiEnabled ? parent.width - width - 4 : 4
                color: Networking.wifiEnabled ? Colors.textOnPrimary : Colors.textVariant
                Behavior on x { Anim { duration: Style.animFast } }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
            }
        }
    }

    RowLayout {
        visible: root.wired
        spacing: 10
        Icon {
            text: "󰈀"
            color: Colors.primary
        }
        StyledText {
            text: "Wired connection active"
            color: Colors.textVariant
        }
    }

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 6
        Layout.bottomMargin: 6
        visible: !Networking.wifiEnabled || root.networks.length === 0
        text: !Networking.wifiEnabled ? "Wi-Fi is off" : root.wifi ? "Searching…" : "No Wi-Fi adapter"
        color: Colors.textVariant
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 340)
        visible: Networking.wifiEnabled && count > 0
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            values: Networking.wifiEnabled ? root.networks : []
        }
        delegate: Rectangle {
            id: row
            required property var modelData
            readonly property bool askingHere: root.asking === modelData
            readonly property bool busy: modelData.stateChanging || modelData.state === ConnectionState.Connecting

            width: list.width
            implicitHeight: col.implicitHeight + 16
            radius: Style.radiusSmall
            color: modelData.connected ? Colors.alpha(Colors.primaryContainer, 0.7) : hover.hovered || askingHere ? Colors.alpha(Colors.surfaceContainerHigh, Style.cardAlpha) : "transparent"
            Behavior on color { CAnim {} }

            Connections {
                target: row.modelData
                function onConnectionFailed(r) {
                    root.failure = root.reason(r);
                    root.asking = row.modelData;
                }
                function onConnectedChanged() {
                    if (row.modelData.connected) {
                        root.failure = "";
                        root.asking = null;
                    }
                }
            }

            HoverHandler { id: hover }

            ColumnLayout {
                id: col
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Icon {
                        text: root.icon(row.modelData.signalStrength)
                        color: row.modelData.connected ? Colors.textOnPrimaryContainer : Colors.text
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        StyledText {
                            Layout.fillWidth: true
                            text: row.modelData.name
                            elide: Text.ElideRight
                            color: row.modelData.connected ? Colors.textOnPrimaryContainer : Colors.text
                        }
                        // Always laid out (even when empty) so every row has the same height;
                        // rows that resize after layout leave the list scrolled past them.
                        StyledText {
                            text: row.busy ? "Connecting…" : row.modelData.connected ? "Connected" : row.modelData.known ? "Saved" : ""
                            font.pixelSize: Style.px(14)
                            color: Colors.textVariant
                        }
                    }
                    Icon {
                        visible: row.modelData.security !== WifiSecurityType.Open
                        text: "󰌾"
                        font.pixelSize: Style.px(15)
                        color: Colors.textVariant
                    }
                    IconButton {
                        visible: row.modelData.connected
                        size: 32
                        icon: "󰅖"
                        label: "Disconnect"
                        onClicked: row.modelData.disconnect()
                    }
                }

                // Password entry for an unsaved secured network.
                RowLayout {
                    Layout.fillWidth: true
                    visible: row.askingHere
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 42
                        radius: Style.radius
                        color: Colors.alpha(Colors.surfaceContainer, Style.cardAlpha)
                        border.width: 1
                        border.color: root.failure ? Colors.error : Colors.outline

                        TextInput {
                            id: psk
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            verticalAlignment: TextInput.AlignVCenter
                            echoMode: TextInput.Password
                            color: Colors.text
                            font.family: Style.fontText
                            font.pixelSize: Style.px(16)
                            clip: true
                            Accessible.role: Accessible.EditableText
                            Accessible.name: `Password for ${row.modelData.name}`
                            onAccepted: {
                                if (text === "")
                                    return;
                                root.failure = "";
                                row.modelData.connectWithPsk(text);
                                text = "";
                            }

                            StyledText {
                                anchors.fill: parent
                                visible: psk.text === ""
                                text: root.failure || "Password"
                                color: root.failure ? Colors.error : Colors.outline
                            }
                        }
                    }
                    IconButton {
                        size: 38
                        icon: "󰁔"
                        label: "Connect"
                        active: true
                        onClicked: psk.accepted()
                    }
                }
            }
            onAskingHereChanged: if (askingHere)
                psk.forceActiveFocus()

            TapHandler {
                enabled: !row.askingHere
                onTapped: root.choose(row.modelData)
            }
        }
    }

    // Footer
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 42
        radius: Style.radius
        color: settingsMouse.containsMouse ? Colors.alpha(Colors.surfaceContainerHigh, Style.cardAlpha) : "transparent"
        Behavior on color { CAnim {} }
        Accessible.role: Accessible.Button
        Accessible.name: "Network settings"
        RowLayout {
            anchors.centerIn: parent
            spacing: 8
            Icon {
                text: "󰒓"
                font.pixelSize: Style.px(16)
                color: Colors.textVariant
            }
            StyledText {
                text: "Network settings"
                color: Colors.textVariant
            }
        }
        MouseArea {
            id: settingsMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                Visibility.closeAll();
                Quickshell.execDetached(["nm-connection-editor"]);
            }
        }
    }
}
