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

    // ---------- left: logo, workspaces, tray ----------
    Row {
        anchors.left: parent.left
        spacing: Style.barGap
        Seg {
            tooltip: "System monitor  ·  right-click: yazi"
            round: true
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "System monitor"
            onClicked: e => e.button === Qt.RightButton ? Quickshell.execDetached(["kitty", "--title", "yazi", "yazi"]) : Visibility.toggle("sysmon", root.screen)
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
            visible: SystemTray.items.values.length > 0
            Tray {}
        }
    }

    // ---------- center: the island ----------
    Row {
        x: Math.round((parent.width - width) / 2)
        spacing: Style.barGap
        Island {
            id: island
            screen: root.screen
            // Same translucent pill as the others; the text takes the island color while audio plays.
            ink: island.playing ? root.isl : Colors.text
        }
    }

    // ---------- right: controls, network + bluetooth + battery, clock, power, notifications ----------
    Row {
        anchors.right: parent.right
        spacing: Style.barGap

        Seg {
            tooltip: Recorder.recording ? `Recording ${Recorder.clock}  ·  stop it in the control center  ·  click: settings` : "Settings  ·  right-click: control center"
            round: true
            interactive: true
            // Red while a screen recording runs.
            color: Recorder.recording ? root.redInk : Colors.alpha(Colors.surface, Style.panelAlpha)
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: "Control center"
            onClicked: e => e.button === Qt.RightButton ? Visibility.toggle("control", root.screen) : Visibility.toggleSettings()
            BarText {
                text: "󰒓"
                color: Recorder.recording ? Colors.textOnError : root.paleTeal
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
            tooltip: Qt.formatDate(clock.date, "dddd, d MMMM yyyy")
            SystemClock {
                id: clock
                precision: SystemClock.Minutes
            }
            BarText {
                text: Qt.formatDateTime(clock.date, "ddd dd · hh:mm AP")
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
        Seg {
            tooltip: `${Notifs.history.length || "No"} notification${Notifs.history.length === 1 ? "" : "s"}${Notifs.dnd ? "  ·  silent" : ""}  ·  right-click: silent`
            id: bell
            readonly property bool unread: Notifs.history.length > 0
            round: true
            interactive: true
            // Light red while there are notifications, the normal pill otherwise.
            color: unread ? root.redInk : Colors.alpha(Colors.surface, Style.panelAlpha)
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: "Notifications"
            onClicked: e => e.button === Qt.RightButton ? Notifs.dnd = !Notifs.dnd : Visibility.toggle("notifications", root.screen)
            BarText {
                text: Notifs.dnd ? "󰂛" : "󰂚"
                color: bell.unread ? Colors.textOnError : root.sandInk
            }
        }
    }
}
