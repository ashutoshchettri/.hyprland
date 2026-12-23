import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.services
import qs.components

// Settings > Bluetooth: adapter switch and devices. Discovers only while
// `active`. Pairing prompts (PIN / confirm) come from blueman-applet's agent.
ColumnLayout {
    id: root

    property bool active: false

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false
    // Paired devices always; new ones only once they report a real name.
    readonly property var devices: (adapter?.devices.values ?? [])
        .filter(d => d.paired || (d.deviceName && d.deviceName !== d.address))
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))

    function icon(name) {
        if (/headset|headphone/.test(name)) return "headphones";
        if (/audio|speaker/.test(name)) return "speaker";
        if (/mouse/.test(name)) return "mouse";
        if (/keyboard/.test(name)) return "keyboard";
        if (/gaming|joystick/.test(name)) return "sports_esports";
        if (/phone/.test(name)) return "smartphone";
        if (/computer/.test(name)) return "computer";
        return "bluetooth";
    }
    function choose(d) {
        if (d.connected || d.pairing || d.state === BluetoothDeviceState.Connecting)
            return;
        if (d.paired) {
            d.connect();
        } else {
            d.trusted = true; // reconnect automatically next time
            d.pair();
        }
    }

    spacing: 20

    onActiveChanged: if (active)
        Qt.callLater(list.positionViewAtBeginning)

    Binding {
        target: root.adapter
        property: "discovering"
        value: root.active && root.on
        when: root.adapter !== null
    }

    StyledText {
        Layout.topMargin: 8
        text: "Bluetooth"
        font.pixelSize: Style.textHeadline
    }

    // Master switch.
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 72
        radius: height / 2
        readonly property color ink: root.on ? Colors.textOnPrimaryContainer : Colors.text
        color: root.on ? Colors.primaryContainer : Colors.surfaceContainerHigh
        Behavior on color { CAnim {} }
        Item {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                text: root.on ? "bluetooth" : "bluetooth_disabled"
                font.pixelSize: Style.px(26)
                color: root.on ? parent.parent.ink : Colors.textVariant
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: 52
                anchors.verticalCenter: parent.verticalCenter
                StyledText {
                    text: "Bluetooth"
                    font.pixelSize: Style.textBody + 3
                    color: parent.parent.parent.ink
                }
                StyledText {
                    text: !root.adapter ? "No adapter" : !root.on ? "Off" : root.devices.filter(d => d.connected).length > 0 ? `${root.devices.filter(d => d.connected).length} connected` : "On"
                    font.pixelSize: Style.textLabel + 1
                    color: root.on ? parent.parent.parent.ink : Colors.textVariant
                }
            }
            M3Switch {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: root.adapter !== null
                checked: root.on
                onToggled: root.adapter.enabled = !root.on
            }
        }
    }

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        visible: !root.on || root.devices.length === 0
        text: !root.adapter ? "No Bluetooth adapter" : !root.on ? "Bluetooth is off" : "Searching…"
        color: Colors.textVariant
    }

    // Devices.
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: root.on && list.count > 0
        color: "transparent"
        clip: true

        ListView {
            id: list
            anchors.fill: parent
            spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel {
                values: root.on ? root.devices : []
            }
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                readonly property int outer: Math.round(20 * Settings.radiusScale)

                width: list.width
                implicitHeight: 72
                topLeftRadius: index === 0 ? outer : Style.shapeXS
                topRightRadius: topLeftRadius
                bottomLeftRadius: index === list.count - 1 ? outer : Style.shapeXS
                bottomRightRadius: bottomLeftRadius
                color: modelData.connected ? Colors.primaryContainer : Colors.surfaceContainerHigh
                Behavior on color { CAnim {} }
                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.name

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
                // Connect right after a new device finishes pairing.
                Connections {
                    target: row.modelData
                    function onPairedChanged() {
                        if (row.modelData.paired && !row.modelData.connected)
                            row.modelData.connect();
                    }
                }
                HoverHandler { id: hover }
                TapHandler {
                    onTapped: root.choose(row.modelData)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 12
                    spacing: 16
                    Icon {
                        Layout.preferredWidth: 28
                        text: root.icon(row.modelData.icon)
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
                        StyledText {
                            visible: text !== ""
                            text: row.modelData.pairing ? "Pairing…"
                                : row.modelData.state === BluetoothDeviceState.Connecting ? "Connecting…"
                                : row.modelData.state === BluetoothDeviceState.Disconnecting ? "Disconnecting…"
                                : row.modelData.connected ? (row.modelData.batteryAvailable ? `Connected · ${Math.round(row.modelData.battery * 100)}%` : "Connected")
                                : row.modelData.paired ? "Paired" : ""
                            font.pixelSize: Style.textLabel + 1
                            color: row.modelData.connected ? Colors.alpha(Colors.textOnPrimaryContainer, 0.8) : Colors.textVariant
                        }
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
            }
        }
    }

    // Tonal button: the full Bluetooth manager.
    Rectangle {
        Layout.alignment: Qt.AlignLeft
        implicitWidth: mgrRow.implicitWidth + 48
        implicitHeight: 48
        radius: height / 2
        color: Colors.secondaryContainer
        Accessible.role: Accessible.Button
        Accessible.name: "Bluetooth manager"
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: Colors.text
            opacity: mgrMouse.pressed ? Style.statePress : mgrMouse.containsMouse ? Style.stateHover : 0
        }
        RowLayout {
            id: mgrRow
            anchors.centerIn: parent
            spacing: 10
            Icon {
                text: "settings"
                font.pixelSize: Style.px(18)
                color: Colors.textOnSecondaryContainer
            }
            StyledText {
                text: "Bluetooth manager"
                color: Colors.textOnSecondaryContainer
            }
        }
        MouseArea {
            id: mgrMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached(["blueman-manager"])
        }
    }
}
