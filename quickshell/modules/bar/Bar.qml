import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import qs.services
import qs.components

// MechaBar: a strip of slanted translucent cells, one per item, accent cells
// for the logo and power ends, the island in its own color. Ported from the old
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
    // mouse battery (VXE via atkctl), polled like the waybar module
    property string mouseText: "󰍽 --"
    property string mouseTip: "Mouse battery"
    property bool mouseOk: false

    function step(e) {
        return e.angleDelta.y > 0 ? 0.05 : -0.05;
    }

    implicitHeight: Style.barHeight

    Process {
        id: mouseProc
        command: [Quickshell.shellPath("scripts/mouse-battery.sh")]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const j = JSON.parse(text);
                    root.mouseText = j.text;
                    root.mouseOk = j.class !== "unavailable";
                    root.mouseTip = j.tooltip || "Mouse battery";
                } catch (e) {
                    console.warn(`mouse-battery.sh: unreadable output: ${e}`);
                }
            }
        }
    }
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: mouseProc.running = true
    }

    // ---------- left: logo, workspaces, tray ----------
    Row {
        anchors.left: parent.left
        spacing: Style.barGap - Style.barSlant
        Seg {
            tooltip: "System monitor  ·  right-click: yazi"
            round: true
            squareLeft: true
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "System monitor"
            onClicked: e => e.button === Qt.RightButton ? Quickshell.execDetached(["footclient", "--title", "yazi", "yazi"]) : Visibility.toggle("sysmon", root.screen)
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

    // ---------- center: notifications, clipboard, island, network, bluetooth ----------
    Row {
        x: Math.round((parent.width - width) / 2)
        spacing: Style.barGap - Style.barSlant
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
        Seg {
            tooltip: "Clipboard"
            round: true
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Clipboard history"
            onClicked: Visibility.toggleLauncher("clipboard")
            BarText {
                text: "󰅍"
                color: root.paleTeal
            }
        }
        Island {
            id: island
            screen: root.screen
            // Accent (like the power pill) when idle, the island color while audio plays.
            color: island.playing ? root.isl : root.acc
            Behavior on color { CAnim {} }
            ink: root.ink
        }
        Seg {
            tooltip: root.wired ? "Wired connection" : root.wifi ? `${root.networkName}  ·  ${Math.round(root.signal * 100)}%` : "Disconnected"
            round: true
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Networks"
            onClicked: e => e.button === Qt.RightButton ? Quickshell.execDetached(["footclient", "nmtui"]) : Visibility.toggle("network", root.screen)
            BarText {
                text: root.wired ? "󰈀" : !root.wifi ? "󰖪" : ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"][Math.min(4, Math.floor(root.signal * 5))]
                color: root.wired || root.wifi ? root.tealInk : root.muted
            }
        }
        Seg {
            tooltip: !root.btOn ? "Bluetooth off" : root.btConnected > 0 ? Bluetooth.devices.values.filter(d => d.connected).map(d => d.name).join(", ") : "Bluetooth on  ·  no devices"
            round: true
            interactive: true
            // Accent while a device is connected, the normal pill otherwise.
            color: root.btConnected > 0 ? root.acc : Colors.alpha(Colors.surface, Style.panelAlpha)
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: "Bluetooth"
            onClicked: e => e.button === Qt.RightButton ? Quickshell.execDetached(["blueman-manager"]) : Visibility.toggle("bluetooth", root.screen)
            BarText {
                text: !root.btOn ? "󰂲" : root.btConnected > 0 ? "󰂱" : "󰂯"
                color: root.btConnected > 0 ? root.ink : root.btOn ? root.paleTeal : root.muted
            }
        }
    }

    // ---------- right: mouse, volume, mic, backlight, battery, controls, power ----------
    Row {
        anchors.right: parent.right
        spacing: Style.barGap - Style.barSlant

        // The phone Relay is paired with: battery while connected; accent while it asks to pair.
        Seg {
            visible: Relay.paired || Relay.pairing !== null
            tooltip: Relay.pairing ? `${Relay.pairing.name} wants to pair`
                : !Relay.connected ? `${Relay.phone?.name ?? "Phone"}  ·  not connected`
                : `${Relay.phone.name}${Relay.battery >= 0 ? `  ·  ${Relay.battery}%${Relay.charging ? " charging" : ""}` : ""}`
            interactive: true
            spacing: 5
            color: Relay.pairing ? root.acc : Colors.alpha(Colors.surface, Style.panelAlpha)
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: "Phone"
            onClicked: Visibility.toggle("relay", root.screen)
            BarText {
                text: Relay.connected ? (Relay.charging ? "󱊥" : "󰄜") : "󱇱"
                color: Relay.pairing ? root.ink : Relay.connected ? root.paleTeal : root.muted
            }
            BarText {
                visible: Relay.connected && Relay.battery >= 0
                text: `${Relay.battery}%`
                color: Relay.pairing ? root.ink : Relay.battery <= 15 ? root.redInk : Colors.text
            }
        }
        Seg {
            tooltip: root.mouseTip
            spacing: 5
            BarText {
                text: "󰍽"
                color: root.mouseOk ? root.paleTeal : root.muted
            }
            BarText {
                text: root.mouseText.slice(root.mouseText.lastIndexOf(" ") + 1)
                color: root.mouseOk ? Colors.text : root.muted
            }
        }
        Seg {
            tooltip: `${Audio.sink?.description ?? "Output"}  ·  ${Audio.muted ? "muted" : Math.round(Audio.volume * 100) + "%"}  ·  scroll to adjust`
            interactive: true
            onClicked: e => e.button === Qt.RightButton ? Audio.toggleMute() : Quickshell.execDetached(["pavucontrol"])
            onWheel: e => Audio.setVolume(Audio.volume + root.step(e))
            spacing: 5
            BarText {
                text: Audio.muted ? "󰖁" : Audio.headphones ? "󰋋" : ["󰕿", "󰖀", "󰕾"][Math.min(2, Math.floor(Audio.volume * 3))]
                color: Audio.muted ? root.muted : root.tealInk
            }
            BarText {
                text: `${Math.round(Audio.volume * 100)}%`
                color: Audio.muted ? root.muted : Colors.text
            }
        }
        Seg {
            tooltip: `${Audio.source?.description ?? "Microphone"}  ·  ${Audio.micMuted ? "muted" : Math.round(Audio.micVolume * 100) + "%"}`
            interactive: true
            onClicked: Audio.toggleMic()
            onWheel: e => Audio.setMicVolume(Audio.micVolume + root.step(e))
            spacing: 5
            BarText {
                text: Audio.micMuted ? "󰍭" : "󰍬"
                color: Audio.micMuted ? root.muted : root.sandInk
            }
            BarText {
                text: `${Math.round(Audio.micVolume * 100)}%`
                color: Audio.micMuted ? root.muted : Colors.text
            }
        }
        Seg {
            tooltip: `Brightness ${Math.round(Brightness.raw * 100)}%  ·  scroll to adjust`
            interactive: true
            onWheel: e => {
                Brightness.set(Brightness.value + root.step(e));
                Brightness.adjusted();
            }
            spacing: 5
            BarText {
                text: ["󰃞", "󰃟", "󰃠"][Math.min(2, Math.floor(Brightness.raw * 3))]
                color: root.paleTeal
            }
            BarText {
                text: `${Math.round(Brightness.raw * 100)}%`
            }
        }
        Seg {
            tooltip: root.batteryTip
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
        Seg {
            tooltip: Recorder.recording ? `Recording ${Recorder.clock}  ·  stop it in the control center` : "Control center"
            round: true
            interactive: true
            // Red while a screen recording runs.
            color: Recorder.recording ? root.redInk : Colors.alpha(Colors.surface, Style.panelAlpha)
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: "Control center"
            onClicked: Visibility.toggle("control", root.screen)
            BarText {
                text: "󰒓"
                color: Recorder.recording ? Colors.textOnError : root.paleTeal
            }
        }
        Seg {
            tooltip: "Power"
            round: true
            squareRight: true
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
