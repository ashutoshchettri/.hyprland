import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import qs.services
import qs.components

// The frame's top edge: every item floats in its own pill, all the same color.
Item {
    id: root

    required property ShellScreen screen

    // Color roles as in Caelestia's bar: status in secondary, clock and logo in tertiary.
    readonly property color acc: Colors.primary
    readonly property color isl: Colors.tertiary
    readonly property color ink: Colors.surface // text on acc
    readonly property color status: Colors.secondary
    readonly property color redInk: Colors.error
    readonly property bool low: level <= 0.2 && !charging && !plugged

    // One size for every bar glyph; Icon (the Propo font) keeps them centered.
    readonly property int iconSize: Style.px(17)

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
    // dropdown terminal: the scratchpad SUPER+A toggles; hiding it keeps its programs running
    readonly property bool termOpen: Mango.active ? Mango.windows.some(w => w.appid === "dropdown" && w.is_visible) : Hyprland.toplevels.values.some(t => t.wayland?.appId === "foot-dropterm" && t.workspace && !t.workspace.name.startsWith("special"))
    function toggleTerm() {
        if (Mango.active)
            Mango.dispatch("toggle_named_scratchpad,dropdown,none,foot --app-id dropdown");
        else
            Quickshell.execDetached(["pypr", "toggle", "term"]);
    }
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
            leftPad: 0 // transparent pill: the glyph itself meets the window edge
            rightPad: 4
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Settings"
            fill: "transparent"
            onClicked: e => e.button === Qt.RightButton ? Quickshell.execDetached(["kitty", "--title", "yazi", "yazi"]) : Visibility.toggleSettings()
            Icon {
                font.pixelSize: root.iconSize
                text: "\uf303" // Arch logo (Nerd Font)
                color: Colors.tertiary
            }
        }
        Seg {
            interactive: true
            buttons: Qt.RightButton // left clicks go through to the workspace numbers
            onClicked: e => {
                if (e.button === Qt.RightButton)
                    Visibility.toggle("overview", root.screen);
            }
            leftPad: 4
            rightPad: 4
            Workspaces {
                screen: root.screen
                muted: Colors.outlineVariant
                subtext: Colors.text
                active: root.acc
                urgent: root.isl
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
            // Same gray pill as the others, in the clock color.
            ink: root.isl
        }
    }

    // ---------- right: phone, levels, bluetooth + network + battery, terminal, notifications, power ----------
    Row {
        id: rightRow
        anchors.right: parent.right
        spacing: Style.barGap

        // A phone asking to pair (Elara Link).
        Seg {
            id: phone
            visible: Relay.pairing !== null // the dashboard shows the phone; the bar only asks to pair
            interactive: true
            spacing: 5
            fill: Relay.pairing ? root.acc : Colors.surfaceContainer
            Accessible.role: Accessible.Button
            Accessible.name: "Phone"
            onClicked: Visibility.toggle("relay", root.screen)
            Icon {
                font.pixelSize: root.iconSize
                text: Relay.connected ? (Relay.charging ? "mobile_charge" : "smartphone") : "mobile_off"
                color: Relay.pairing ? root.ink : root.status
            }
            BarText {
                visible: Relay.connected && Relay.battery >= 0
                text: `${Relay.battery}%`
                color: Relay.pairing ? root.ink : Relay.battery <= 20 ? root.redInk : root.status
            }
        }
        // Brightness, volume and microphone: one pill, icon and percentage each; a click opens the control center.
        Seg {
            spacing: 14
            MouseArea {
                visible: Brightness.available
                implicitWidth: brightRow.implicitWidth
                implicitHeight: brightRow.implicitHeight
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: "Brightness"
                onPressed: Visibility.toggle("control", root.screen) // on press: see Seg.qml
                RowLayout {
                    id: brightRow
                    spacing: 5
                    Icon { font.pixelSize: root.iconSize; text: "brightness_6"; color: root.status }
                    BarText { text: `${Math.round(Brightness.raw * 100)}%` }
                }
            }
            MouseArea {
                implicitWidth: volRow.implicitWidth
                implicitHeight: volRow.implicitHeight
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: "Volume"
                onPressed: Visibility.toggle("control", root.screen) // on press: see Seg.qml
                RowLayout {
                    id: volRow
                    spacing: 5
                    Icon { font.pixelSize: root.iconSize; text: Audio.icon; color: root.status }
                    BarText { text: `${Math.round(Audio.volume * 100)}%` }
                }
            }
            MouseArea {
                visible: Audio.source !== null
                implicitWidth: micRow.implicitWidth
                implicitHeight: micRow.implicitHeight
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: "Microphone"
                onPressed: Visibility.toggle("control", root.screen) // on press: see Seg.qml
                RowLayout {
                    id: micRow
                    spacing: 5
                    Icon { font.pixelSize: root.iconSize; text: Audio.micMuted ? "mic_off" : "mic"; color: root.status }
                    BarText { text: `${Math.round(Audio.micVolume * 100)}%` }
                }
            }
        }
        // Network and battery share one pill; network is still clickable.
        Seg {
            tooltip: [
                root.wired ? "Wired connection" : root.wifi ? `${root.networkName} · ${Math.round(root.signal * 100)}%` : "Wi-Fi disconnected",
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
                onPressed: e => e.button === Qt.RightButton ? Quickshell.execDetached(["kitty", "nmtui"]) : Visibility.toggle("network", root.screen) // on press: see Seg.qml
                Icon {
                    font.pixelSize: root.iconSize
                    id: netIcon
                    text: root.wired ? "lan" : !root.wifi ? "wifi_off" : ["signal_wifi_0_bar", "network_wifi_1_bar", "network_wifi_2_bar", "network_wifi_3_bar", "signal_wifi_4_bar"][Math.min(4, Math.floor(root.signal * 5))]
                    color: root.status
                }
            }
            // Bluetooth: click opens the dialog, right click the manager.
            MouseArea {
                implicitWidth: btIcon.implicitWidth
                implicitHeight: btIcon.implicitHeight
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                Accessible.role: Accessible.Button
                Accessible.name: "Bluetooth"
                onPressed: e => e.button === Qt.RightButton ? Quickshell.execDetached(["blueman-manager"]) : Visibility.toggle("bluetooth", root.screen) // on press: see Seg.qml
                Icon {
                    id: btIcon
                    font.pixelSize: root.iconSize
                    text: !root.btOn ? "bluetooth_disabled" : root.btConnected > 0 ? "bluetooth_connected" : "bluetooth"
                    color: root.status
                }
            }
            RowLayout {
                visible: root.battery?.isLaptopBattery ?? false
                spacing: 5
                Icon {
                    font.pixelSize: root.iconSize
                    text: root.charging ? "battery_charging_full" : root.plugged ? "power" : ["battery_1_bar", "battery_2_bar", "battery_3_bar", "battery_4_bar", "battery_5_bar", "battery_full"][Math.min(5, Math.floor(root.level * 6))]
                    color: root.low ? root.redInk : root.status
                }
                BarText {
                    text: `${Math.round(root.level * 100)}%`
                    color: root.low ? root.redInk : root.status
                }
            }
        }
        Seg {
            visible: !Niri.active // niri has no scratchpads
            wide: true
            fill: root.termOpen ? Colors.alert : Colors.surfaceContainer
            interactive: true
            buttons: Qt.LeftButton
            tooltip: "Terminal"
            Accessible.role: Accessible.Button
            Accessible.name: "Terminal"
            onClicked: root.toggleTerm()
            Icon {
                font.pixelSize: root.iconSize
                text: "terminal"
                color: root.termOpen ? "white" : root.status
            }
        }
        Seg {
            id: bell
            readonly property bool unread: Notifs.history.length > 0
            wide: true
            fill: unread ? Colors.alert : Colors.surfaceContainer
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Notifications"
            onClicked: e => e.button === Qt.RightButton ? Notifs.dnd = !Notifs.dnd : Visibility.toggle("notifications", root.screen)
            Icon {
                font.pixelSize: root.iconSize
                text: Notifs.dnd ? "notifications_off" : "notifications"
                color: bell.unread ? "white" : root.status
            }
        }
        Seg {
            rightPad: 0 // transparent pill: the glyph itself meets the window edge
            leftPad: 4
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Power"
            fill: "transparent"
            onClicked: Visibility.toggle("power", root.screen)
            Icon {
                font.pixelSize: root.iconSize
                text: "⏻" // the glyph the power menu uses for Shut down
                color: Colors.error
            }
        }
    }
}
