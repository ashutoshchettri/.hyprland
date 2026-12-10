import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.services
import qs.components

// Opened from the Bluetooth pill: adapter switch and devices. Discovers only
// while open. Pairing prompts (PIN / confirm) come from blueman-applet's agent.
DropPanel {
    origin: Item.TopRight
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false
    // Paired devices always; new ones only once they report a real name.
    readonly property var devices: (adapter?.devices.values ?? [])
        .filter(d => d.paired || (d.deviceName && d.deviceName !== d.address))
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))

    function icon(name) {
        if (/headset|headphone/.test(name)) return "󰋋";
        if (/audio|speaker/.test(name)) return "󰓃";
        if (/mouse/.test(name)) return "󰍽";
        if (/keyboard/.test(name)) return "󰌌";
        if (/gaming|joystick/.test(name)) return "󰊴";
        if (/phone/.test(name)) return "󰄜";
        if (/computer/.test(name)) return "󰟀";
        return "󰂯";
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


    onOpenChanged: if (open)
        Qt.callLater(list.positionViewAtBeginning) // after layout; the drawer is reused, so start at the connected devices

    Binding {
        target: root.adapter
        property: "discovering"
        value: root.open && root.on
        when: root.adapter !== null
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 425
        spacing: 10
        Icon {
            text: root.on ? "󰂯" : "󰂲"
            color: Colors.primary
            font.pixelSize: Style.px(22)
        }
        StyledText {
            Layout.fillWidth: true
            text: "Bluetooth"
            font.pixelSize: Style.px(20)
        }
        Rectangle {
            visible: root.adapter !== null
            implicitWidth: 55
            implicitHeight: 30
            radius: 15
            color: root.on ? Colors.primary : Colors.surfaceContainerHighest
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.CheckBox
            Accessible.name: "Bluetooth"
            Accessible.checked: root.on
            Rectangle {
                width: 22
                height: 22
                radius: 11
                y: 4
                x: root.on ? parent.width - width - 4 : 4
                color: root.on ? Colors.textOnPrimary : Colors.textVariant
                Behavior on x { Anim { duration: Style.animFast } }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.adapter.enabled = !root.on
            }
        }
    }

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 6
        Layout.bottomMargin: 6
        visible: !root.on || root.devices.length === 0
        text: !root.adapter ? "No Bluetooth adapter" : !root.on ? "Bluetooth is off" : "Searching…"
        color: Colors.textVariant
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 340)
        visible: root.on && count > 0
        clip: true
        spacing: 2
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel {
            values: root.on ? root.devices : []
        }
        delegate: Rectangle {
            id: row
            required property var modelData
            readonly property bool busy: modelData.pairing || modelData.state === BluetoothDeviceState.Connecting || modelData.state === BluetoothDeviceState.Disconnecting

            width: list.width
            implicitHeight: 65
            radius: Style.radiusSmall
            color: modelData.connected ? Colors.alpha(Colors.primaryContainer, 0.7) : hover.hovered ? Colors.alpha(Colors.surfaceContainerHigh, Style.cardAlpha) : "transparent"
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.ListItem
            Accessible.name: modelData.name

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
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 12

                Icon {
                    text: root.icon(row.modelData.icon)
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
                    StyledText {
                        visible: text !== ""
                        text: row.modelData.pairing ? "Pairing…"
                            : row.modelData.state === BluetoothDeviceState.Connecting ? "Connecting…"
                            : row.modelData.state === BluetoothDeviceState.Disconnecting ? "Disconnecting…"
                            : row.modelData.connected ? (row.modelData.batteryAvailable ? `Connected · ${Math.round(row.modelData.battery * 100)}%` : "Connected")
                            : row.modelData.paired ? "Paired" : ""
                        font.pixelSize: Style.px(14)
                        color: Colors.textVariant
                    }
                }
                IconButton {
                    visible: row.modelData.connected
                    size: 32
                    icon: "󰅖"
                    label: "Disconnect"
                    onClicked: row.modelData.disconnect()
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 42
        radius: Style.radius
        color: settingsMouse.containsMouse ? Colors.alpha(Colors.surfaceContainerHigh, Style.cardAlpha) : "transparent"
        Behavior on color { CAnim {} }
        Accessible.role: Accessible.Button
        Accessible.name: "Bluetooth settings"
        RowLayout {
            anchors.centerIn: parent
            spacing: 8
            Icon {
                text: "󰒓"
                font.pixelSize: Style.px(16)
                color: Colors.textVariant
            }
            StyledText {
                text: "Bluetooth settings"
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
                Quickshell.execDetached(["blueman-manager"]);
            }
        }
    }
}
