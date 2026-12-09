import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import qs.services
import qs.components

// Floating bar of pills: one translucent pill per item, accent pills for the
// logo and power ends, the island in its own color. Ported from the old
// Tidepool waybar (see git history); palette slots map onto the matugen roles.
Item {
    id: root

    required property ShellScreen screen

    readonly property color acc: Colors.primary
    readonly property color isl: Colors.tertiary
    readonly property color ink: Colors.surface // text on acc / isl
    readonly property color muted: Colors.outline
    readonly property color subtext: Colors.textVariant
    readonly property color tealInk: Colors.primary
    readonly property color sandInk: Colors.tertiary
    readonly property color redInk: Colors.error
    readonly property color alertRed: "#d32f2f" // solid red for alert pills; the palette's error role is pale pink in dark mode
    readonly property color alertInk: "white"
    readonly property color paleTeal: Colors.secondary

    // Both bar-end buttons use the same glyph size, so the pills match.
    readonly property int endGlyphSize: 16

    // network
    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi && d.connected) ?? null
    readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property var network: wifi?.networks.values.find(n => n.connected) ?? null
    readonly property real signal: network?.signalStrength ?? 0
    readonly property string networkName: network?.name ?? "Wi-Fi"
    // bluetooth
    readonly property bool btOn: Bluetooth.defaultAdapter?.enabled ?? false
    readonly property int btConnected: Bluetooth.devices.values.filter(d => d.connected).length
    // battery
    readonly property var battery: UPower.displayDevice
    readonly property real level: battery?.percentage ?? 0
    readonly property bool charging: battery?.state === UPowerDeviceState.Charging
    readonly property bool plugged: battery?.state === UPowerDeviceState.FullyCharged || battery?.state === UPowerDeviceState.PendingCharge
    readonly property string batteryTip: {
        const pct = `${Math.round(level * 100)}%`;
        const t = s => s > 0 ? ` · ${Math.floor(s / 3600)}h ${Math.floor(s % 3600 / 60)}m` : "";
        return charging ? `Charging ${pct}${t(battery.timeToFull)} to full`
            : plugged ? `Plugged in ${pct}`
            : `On battery ${pct}${t(battery.timeToEmpty)} left`;
    }
    implicitHeight: Style.barHeight

    readonly property Item pillsLeft: leftRow
    readonly property Item pillsCenter: centerRow
    readonly property Item pillsRight: rightRow

    // ---------- left: logo, workspaces, tray ----------
    Row {
        id: leftRow
        anchors.left: parent.left
        spacing: Style.barGap
        Seg {
            tooltip: "Settings  ·  right-click: yazi"
            round: true
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Settings"
            onClicked: e => e.button === Qt.RightButton ? Quickshell.execDetached(["kitty", "--title", "yazi", "yazi"]) : Visibility.toggleSettings()
            BarText {
                text: ""
                font.pixelSize: root.endGlyphSize
                color: root.tealInk
            }
        }
        Seg {
            tooltip: "Workspaces  ·  right-click: overview"
            interactive: true
            buttons: Qt.RightButton // left clicks go through to the workspace numbers
            onClicked: e => {
                if (e.button === Qt.RightButton)
                    Visibility.toggle("overview", root.screen);
            }
            leftPad: 6
            rightPad: 6
            Workspaces {
                screen: root.screen
                muted: root.muted
                subtext: root.subtext
                active: root.tealInk
                urgent: root.sandInk
            }
        }
        Seg {
            visible: Settings.showTray && SystemTray.items.values.length > 0
            Tray {}
        }
    }

    // ---------- center: the island ----------
    Row {
        id: centerRow
        x: Math.round((parent.width - width) / 2)
        spacing: Style.barGap
        Island {
            id: island
            screen: root.screen
            // Same gray pill as the others; the text takes the island color while audio plays.
            ink: island.playing ? root.isl : Colors.text
        }
    }

    // ---------- right: phone, network + bluetooth + battery, notifications, power ----------
    Row {
        id: rightRow
        anchors.right: parent.right
        spacing: Style.barGap

        // The paired phone (Elara Link): battery while connected, red while it has notifications,
        // accent while it asks to pair.
        Seg {
            id: phone
            readonly property bool alert: Notifs.phoneCount > 0
            visible: Relay.paired || Relay.pairing !== null
            tooltip: Relay.pairing ? `${Relay.pairing.name} wants to pair`
                : `${!Relay.connected ? `${Relay.phone?.name ?? "Phone"}  ·  not connected`
                : `${Relay.phone.name}${Relay.battery >= 0 ? `  ·  ${Relay.battery}%${Relay.charging ? " charging" : ""}` : ""}`}${alert ? `  ·  ${Notifs.phoneCount} notification${Notifs.phoneCount === 1 ? "" : "s"}` : ""}`
            interactive: true
            spacing: 5
            color: alert ? root.alertRed : Relay.pairing ? root.acc : Colors.surfaceContainer
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: "Phone"
            onClicked: Visibility.toggle("relay", root.screen)
            BarText {
                text: Relay.connected ? (Relay.charging ? "󱊥" : "󰄜") : "󱇱"
                color: phone.alert ? root.alertInk : Relay.pairing ? root.ink : Relay.connected ? root.paleTeal : root.muted
            }
            BarText {
                visible: Relay.connected && Relay.battery >= 0
                text: `${Relay.battery}%`
                color: phone.alert ? root.alertInk : Relay.pairing ? root.ink : Relay.battery <= 15 ? root.redInk : Colors.text
            }
        }
        // Network, bluetooth and battery share one pill; network and bluetooth are still clickable.
        Seg {
            tooltip: [
                root.wired ? "Wired connection" : root.wifi ? `${root.networkName} · ${Math.round(root.signal * 100)}%` : "Wi-Fi disconnected",
                !root.btOn ? "Bluetooth off" : root.btConnected > 0 ? Bluetooth.devices.values.filter(d => d.connected).map(d => d.name).join(", ") : "Bluetooth on · no devices",
                root.battery?.isLaptopBattery ? root.batteryTip : ""
            ].filter(s => s).join("\n")
            spacing: 14
            MouseArea {
                implicitWidth: netIcon.implicitWidth
                implicitHeight: netIcon.implicitHeight
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                Accessible.role: Accessible.Button
                Accessible.name: "Networks"
                onClicked: e => e.button === Qt.RightButton ? Quickshell.execDetached(["kitty", "nmtui"]) : Visibility.toggle("network", root.screen)
                BarText {
                    id: netIcon
                    text: root.wired ? "󰈀" : !root.wifi ? "󰖪" : ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"][Math.min(4, Math.floor(root.signal * 5))]
                    color: root.wired || root.wifi ? root.tealInk : root.muted
                }
            }
            MouseArea {
                implicitWidth: btIcon.implicitWidth
                implicitHeight: btIcon.implicitHeight
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                Accessible.role: Accessible.Button
                Accessible.name: "Bluetooth"
                onClicked: e => e.button === Qt.RightButton ? Quickshell.execDetached(["blueman-manager"]) : Visibility.toggle("bluetooth", root.screen)
                BarText {
                    id: btIcon
                    text: !root.btOn ? "󰂲" : root.btConnected > 0 ? "󰂱" : "󰂯"
                    color: root.btConnected > 0 ? root.acc : root.btOn ? root.paleTeal : root.muted
                }
            }
            Row {
                visible: root.battery?.isLaptopBattery ?? false
                spacing: 5
                BarText {
                    text: root.charging ? "󰂄" : root.plugged ? "󰚥" : ["󰁺", "󰁼", "󰁾", "󰂀", "󰂂", "󰁹"][Math.min(5, Math.floor(root.level * 6))]
                    color: root.charging || root.plugged ? root.tealInk : root.level <= 0.15 ? root.redInk : root.level <= 0.30 ? root.sandInk : root.paleTeal
                }
                BarText {
                    text: `${Math.round(root.level * 100)}%`
                    color: root.level <= 0.15 ? root.redInk : Colors.text
                }
            }
        }
        Seg {
            id: bell
            readonly property bool unread: Notifs.history.length > 0
            tooltip: `${Notifs.history.length || "No"} notification${Notifs.history.length === 1 ? "" : "s"}${Notifs.dnd ? "  ·  silent" : ""}  ·  right-click: silent`
            round: true
            interactive: true
            color: unread ? root.alertRed : Colors.surfaceContainer
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: "Notifications"
            onClicked: e => e.button === Qt.RightButton ? Notifs.dnd = !Notifs.dnd : Visibility.toggle("notifications", root.screen)
            BarText {
                text: Notifs.dnd ? "󰂛" : "󰂚"
                color: bell.unread ? root.alertInk : root.sandInk
            }
        }
        Seg {
            tooltip: "Power"
            round: true
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Power"
            onClicked: Visibility.toggle("power", root.screen)
            BarText {
                text: "󰐥"
                font.pixelSize: root.endGlyphSize
                color: root.redInk
            }
        }
    }
}
