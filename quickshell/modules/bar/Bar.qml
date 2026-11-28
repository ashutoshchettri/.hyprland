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
        const t = s => s > 0 ? ` · ${Math.floor(s / 3600)}h ${Math.round(s % 3600 / 60)}m` : "";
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
        spacing: Style.barGap
        Seg {
            tooltip: "System monitor  ·  right-click: yazi"
            round: true
            color: root.acc
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "System monitor"
            onClicked: e => e.button === Qt.RightButton ? Quickshell.execDetached(["footclient", "--title", "yazi", "yazi"]) : Visibility.toggle("sysmon", root.screen)
            BarText {
                text: ""
                font.pixelSize: 16
                color: root.ink
            }
        }
        Seg {
            tooltip: "Workspaces"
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

    // ---------- center: notifications, calendar, island, network, bluetooth ----------
    Row {
        x: Math.round((parent.width - width) / 2)
        spacing: Style.barGap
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
                color: bell.unread ? Colors.textOnError : Colors.text
            }
        }
        Seg {
            tooltip: "Calendar"
            round: true
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Calendar"
            onClicked: Visibility.toggle("calendar", root.screen)
            BarText {
                text: "󰃭"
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
                color: root.wired || root.wifi ? Colors.text : root.muted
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
                color: root.btConnected > 0 ? root.ink : root.btOn ? Colors.text : root.muted
            }
        }
    }

    // ---------- right: mouse, volume, mic, backlight, battery, controls, power ----------
    Row {
        anchors.right: parent.right
        spacing: Style.barGap
        Seg {
            tooltip: root.mouseTip
            BarText {
                text: root.mouseText
                color: root.mouseOk ? Colors.text : root.muted
            }
        }
        Seg {
            tooltip: `${Audio.sink?.description ?? "Output"}  ·  ${Audio.muted ? "muted" : Math.round(Audio.volume * 100) + "%"}  ·  scroll to adjust`
            interactive: true
            onClicked: e => e.button === Qt.RightButton ? Audio.toggleMute() : Quickshell.execDetached(["pavucontrol"])
            onWheel: e => Audio.setVolume(Audio.volume + root.step(e))
            BarText {
                text: `${Audio.muted ? "󰖁" : Audio.headphones ? "󰋋" : ["󰕿", "󰖀", "󰕾"][Math.min(2, Math.floor(Audio.volume * 3))]} ${Math.round(Audio.volume * 100)}%`
                color: Audio.muted ? root.muted : Colors.text
            }
        }
        Seg {
            tooltip: `${Audio.source?.description ?? "Microphone"}  ·  ${Audio.micMuted ? "muted" : Math.round(Audio.micVolume * 100) + "%"}`
            interactive: true
            onClicked: Audio.toggleMic()
            onWheel: e => Audio.setMicVolume(Audio.micVolume + root.step(e))
            BarText {
                text: `${Audio.micMuted ? "󰍭" : "󰍬"} ${Math.round(Audio.micVolume * 100)}%`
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
            BarText {
                text: `${["󰃞", "󰃟", "󰃠"][Math.min(2, Math.floor(Brightness.raw * 3))]} ${Math.round(Brightness.raw * 100)}%`
            }
        }
        Seg {
            tooltip: root.batteryTip
            visible: root.battery?.isLaptopBattery ?? false
            BarText {
                text: `${root.charging ? "󰂄" : root.plugged ? "󰚥" : ["󰁺", "󰁼", "󰁾", "󰂀", "󰂂", "󰁹"][Math.min(5, Math.floor(root.level * 6))]} ${Math.round(root.level * 100)}%`
                color: root.charging || root.plugged ? root.tealInk : root.level <= 0.15 ? root.redInk : root.level <= 0.30 ? root.sandInk : Colors.text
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
                color: Recorder.recording ? Colors.textOnError : Colors.text
            }
        }
        Seg {
            tooltip: "Power"
            round: true
            color: root.acc
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Power"
            onClicked: Visibility.toggle("power", root.screen)
            BarText {
                text: "󰐥"
                font.pixelSize: 18 // matches the Arch logo's visual size
                // The glyph's ink sits 1 px left inside its advance width; nudge it to the optical center.
                transform: Translate { x: 1 }
                color: root.ink
            }
        }
    }
}
