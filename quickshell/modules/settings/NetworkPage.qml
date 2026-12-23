import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import qs.services
import qs.components

// Settings > Network: Wi-Fi switch and the list of nearby networks. Scans only
// while `active`. Secured networks that aren't saved ask for a password inline;
// it is handed to NetworkManager and cleared, never stored here.
ColumnLayout {
    id: root

    property bool active: false

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wired: Networking.devices.values.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property var networks: (wifi?.networks.values ?? [])
        .filter(n => n.name)
        .sort((a, b) => b.connected - a.connected || b.signalStrength - a.signalStrength)
    property var asking: null // network waiting for a password
    property string failure: ""

    function icon(s) {
        return ["signal_wifi_0_bar", "network_wifi_1_bar", "network_wifi_2_bar", "network_wifi_3_bar", "wifi"][Math.min(4, Math.floor(s * 5))];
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

    spacing: 20

    Binding {
        target: root.wifi
        property: "scannerEnabled"
        value: root.active
        when: root.wifi !== null
    }
    onActiveChanged: {
        asking = null;
        failure = "";
        if (active)
            Qt.callLater(list.positionViewAtBeginning);
    }

    StyledText {
        Layout.topMargin: 8
        text: "Network"
        font.pixelSize: Style.textHeadline
    }

    // Master switch.
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 72
        radius: height / 2
        readonly property color ink: Networking.wifiEnabled ? Colors.textOnPrimaryContainer : Colors.text
        color: Networking.wifiEnabled ? Colors.primaryContainer : Colors.surfaceContainerHigh
        Behavior on color { CAnim {} }
        Item {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                text: Networking.wifiEnabled ? "wifi" : "wifi_off"
                font.pixelSize: Style.px(26)
                color: Networking.wifiEnabled ? parent.parent.ink : Colors.textVariant
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 52
                anchors.verticalCenter: parent.verticalCenter
                StyledText {
                    text: "Wi-Fi"
                    font.pixelSize: Style.textBody + 3
                    color: parent.parent.parent.ink
                }
                StyledText {
                    text: !Networking.wifiEnabled ? "Off" : root.networks.find(n => n.connected)?.name ?? (root.wired ? "Wired connection active" : "Not connected")
                    font.pixelSize: Style.textLabel + 1
                    color: Networking.wifiEnabled ? parent.parent.parent.ink : Colors.textVariant
                }
            }
            M3Switch {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                checked: Networking.wifiEnabled
                onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            }
        }
    }

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        visible: !Networking.wifiEnabled || root.networks.length === 0
        text: !Networking.wifiEnabled ? "Wi-Fi is off" : root.wifi ? "Searching…" : "No Wi-Fi adapter"
        color: Colors.textVariant
    }

    // Networks.
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: Networking.wifiEnabled && list.count > 0
        color: "transparent"
        clip: true

        ListView {
            id: list
            anchors.fill: parent
            spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel {
                values: Networking.wifiEnabled ? root.networks : []
            }
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                readonly property int outer: Math.round(20 * Settings.radiusScale)
                readonly property bool askingHere: root.asking === modelData
                readonly property bool busy: modelData.stateChanging || modelData.state === ConnectionState.Connecting

                width: list.width
                implicitHeight: col.implicitHeight + 24
                topLeftRadius: index === 0 ? outer : Style.shapeXS
                topRightRadius: topLeftRadius
                bottomLeftRadius: index === list.count - 1 ? outer : Style.shapeXS
                bottomRightRadius: bottomLeftRadius
                color: modelData.connected ? Colors.primaryContainer : Colors.surfaceContainerHigh
                Behavior on color { CAnim {} }

                Rectangle {
                    anchors.fill: parent
                    topLeftRadius: row.topLeftRadius
                    topRightRadius: row.topRightRadius
                    bottomLeftRadius: row.bottomLeftRadius
                    bottomRightRadius: row.bottomRightRadius
                    color: Colors.text
                    opacity: hover.hovered && !row.modelData.connected ? Style.stateHover : 0
                    Behavior on opacity { Anim { duration: Style.animFast } }
                }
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
                    anchors.leftMargin: 20
                    anchors.rightMargin: 12
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 16
                        Icon {
                            Layout.preferredWidth: 28
                            text: root.icon(row.modelData.signalStrength)
                            font.pixelSize: Style.px(22)
                            color: row.modelData.connected ? Colors.textOnPrimaryContainer : Colors.text
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            StyledText {
                                Layout.fillWidth: true
                                text: row.modelData.name
                                font.pixelSize: Style.textBody + 2
                                elide: Text.ElideRight
                                color: row.modelData.connected ? Colors.textOnPrimaryContainer : Colors.text
                            }
                            // Always has text, so every row has the same height; rows that
                            // resize after layout leave the list scrolled past them.
                            StyledText {
                                text: row.busy ? "Connecting…" : row.modelData.connected ? "Connected" : row.modelData.known ? "Saved" : row.modelData.security === WifiSecurityType.Open ? "Open" : "Secured"
                                font.pixelSize: Style.textLabel + 1
                                color: row.modelData.connected ? Colors.alpha(Colors.textOnPrimaryContainer, 0.8) : Colors.textVariant
                            }
                        }
                        Icon {
                            visible: row.modelData.security !== WifiSecurityType.Open
                            text: "lock"
                            font.pixelSize: Style.px(16)
                            color: row.modelData.connected ? Colors.textOnPrimaryContainer : Colors.textVariant
                        }
                        IconButton {
                            visible: row.modelData.connected
                            size: 36
                            icon: "close"
                            label: "Disconnect"
                            fg: Colors.textOnPrimaryContainer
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
                            implicitHeight: 48
                            radius: height / 2
                            color: Colors.surfaceContainerHighest
                            border.width: root.failure ? 2 : 0
                            border.color: Colors.error
                            TextInput {
                                id: psk
                                anchors.fill: parent
                                anchors.leftMargin: 20
                                anchors.rightMargin: 20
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
                            size: 48
                            icon: "arrow_forward"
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
    }

    // Tonal button: the full connection editor.
    Rectangle {
        Layout.alignment: Qt.AlignLeft
        implicitWidth: editRow.implicitWidth + 48
        implicitHeight: 48
        radius: height / 2
        color: Colors.secondaryContainer
        Accessible.role: Accessible.Button
        Accessible.name: "Network settings"
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: Colors.text
            opacity: editMouse.pressed ? Style.statePress : editMouse.containsMouse ? Style.stateHover : 0
        }
        RowLayout {
            id: editRow
            anchors.centerIn: parent
            spacing: 10
            Icon {
                text: "settings"
                font.pixelSize: Style.px(18)
                color: Colors.textOnSecondaryContainer
            }
            StyledText {
                text: "Connection editor"
                color: Colors.textOnSecondaryContainer
            }
        }
        MouseArea {
            id: editMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached(["nm-connection-editor"])
        }
    }
}
