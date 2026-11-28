import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import qs.services

// Floating segmented bar, a port of the old Tidepool waybar (see git history): no background, alternating segments joined by slanted edges,
// accent caps at both ends. Palette slots map onto the matugen roles.
Item {
    id: root

    required property ShellScreen screen

    readonly property color s1: Colors.surface
    readonly property color s2: Colors.surfaceContainer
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
    readonly property real signal: wifi?.networks.values.find(n => n.connected)?.signalStrength ?? 0
    // battery
    readonly property var battery: UPower.displayDevice
    readonly property real level: battery?.percentage ?? 0
    readonly property bool charging: battery?.state === UPowerDeviceState.Charging
    readonly property bool plugged: battery?.state === UPowerDeviceState.FullyCharged || battery?.state === UPowerDeviceState.PendingCharge
    // mouse battery (VXE via atkctl), polled like the waybar module
    property string mouseText: "󰍽 --"
    property bool mouseOk: false

    function step(e) {
        return e.angleDelta.y > 0 ? 0.05 : -0.05;
    }

    implicitHeight: Style.barHeight
    // One layer, so overlapping slant pieces don't double-blend when translucent.
    layer.enabled: true
    opacity: Style.barOpacity

    Process {
        id: mouseProc
        command: [Quickshell.shellPath("scripts/mouse-battery.sh")]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const j = JSON.parse(text);
                    root.mouseText = j.text;
                    root.mouseOk = j.class !== "unavailable";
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

        Seg {
            color: root.acc
            topLeftRadius: 10
            bottomLeftRadius: 10
            leftPad: 12
            rightPad: 6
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
        Slant { down: true; fromColor: root.acc; toColor: root.s1 }
        Seg {
            color: root.s1
            leftPad: 4
            rightPad: 4
            Workspaces {
                screen: root.screen
                muted: root.muted
                subtext: root.subtext
                active: root.tealInk
                urgent: root.sandInk
            }
        }
        Slant { down: true; fromColor: root.s1; toColor: root.s2 }
        Seg {
            color: root.s2
            leftPad: SystemTray.items.values.length > 0 ? 9 : 0
            rightPad: leftPad
            Tray {}
        }
        Slant { down: true; fromColor: root.s2 }
    }

    // ---------- center: notifications, island, calendar, network ----------
    Row {
        x: Math.round((parent.width - width) / 2)

        Slant { down: false; toColor: root.s2 }
        Seg {
            color: root.s2
            spacing: 0
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Notifications"
            onClicked: e => e.button === Qt.RightButton ? Notifs.dnd = !Notifs.dnd : Visibility.toggle("notifications", root.screen)
            BarText {
                text: Notifs.dnd ? "󰂛" : "󰂚"
            }
            BarText {
                Layout.alignment: Qt.AlignTop
                visible: Notifs.history.length > 0
                text: "●"
                font.pixelSize: 7
                color: root.sandInk
            }
        }
        Slant { down: false; fromColor: root.s2; toColor: root.isl }
        Island {
            screen: root.screen
            color: root.isl
            ink: root.ink
        }
        Slant { down: true; fromColor: root.isl; toColor: root.s1 }
        Seg {
            color: root.s1
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Calendar"
            onClicked: Visibility.toggle("calendar", root.screen)
            BarText {
                text: "󰃭"
            }
        }
        Slant { down: true; fromColor: root.s1; toColor: root.s2 }
        Seg {
            color: root.s2
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Control center"
            onClicked: e => e.button === Qt.RightButton ? Quickshell.execDetached(["footclient", "nmtui"]) : Visibility.toggle("control", root.screen)
            BarText {
                text: root.wired ? "󰈀" : !root.wifi ? "󰖪" : ["󰤯", "󰤟", "󰤢", "󰤥", "󰤨"][Math.min(4, Math.floor(root.signal * 5))]
                color: root.wired || root.wifi ? Colors.text : root.muted
            }
        }
        Slant { down: true; fromColor: root.s2 }
    }

    // ---------- right: mouse, volume, mic, backlight, battery, controls, power ----------
    Row {
        anchors.right: parent.right

        Slant { down: false; toColor: root.s1 }
        Seg {
            color: root.s1
            BarText {
                text: root.mouseText
                color: root.mouseOk ? Colors.text : root.muted
            }
        }
        Slant { down: false; fromColor: root.s1; toColor: root.s2 }
        Seg {
            color: root.s2
            interactive: true
            onClicked: e => e.button === Qt.RightButton ? Audio.toggleMute() : Quickshell.execDetached(["pavucontrol"])
            onWheel: e => Audio.setVolume(Audio.volume + root.step(e))
            BarText {
                text: `${Audio.muted ? "󰖁" : Audio.headphones ? "󰋋" : ["󰕿", "󰖀", "󰕾"][Math.min(2, Math.floor(Audio.volume * 3))]} ${Math.round(Audio.volume * 100)}%`
                color: Audio.muted ? root.muted : Colors.text
            }
        }
        Slant { down: false; fromColor: root.s2; toColor: root.s1 }
        Seg {
            color: root.s1
            interactive: true
            onClicked: Audio.toggleMic()
            onWheel: e => Audio.setMicVolume(Audio.micVolume + root.step(e))
            BarText {
                text: `${Audio.micMuted ? "󰍭" : "󰍬"} ${Math.round(Audio.micVolume * 100)}%`
                color: Audio.micMuted ? root.muted : Colors.text
            }
        }
        Slant { down: false; fromColor: root.s1; toColor: root.s2 }
        Seg {
            color: root.s2
            interactive: true
            onWheel: e => {
                Brightness.set(Brightness.value + root.step(e));
                Brightness.adjusted();
            }
            BarText {
                text: `${["󰃞", "󰃟", "󰃠"][Math.min(2, Math.floor(Brightness.raw * 3))]} ${Math.round(Brightness.raw * 100)}%`
            }
        }
        Slant { down: false; fromColor: root.s2; toColor: root.s1 }
        Seg {
            color: root.s1
            visible: root.battery?.isLaptopBattery ?? false
            BarText {
                text: `${root.charging ? "󰂄" : root.plugged ? "󰚥" : ["󰁺", "󰁼", "󰁾", "󰂀", "󰂂", "󰁹"][Math.min(5, Math.floor(root.level * 6))]} ${Math.round(root.level * 100)}%`
                color: root.charging || root.plugged ? root.tealInk : root.level <= 0.15 ? root.redInk : root.level <= 0.30 ? root.sandInk : Colors.text
            }
        }
        Slant { down: false; fromColor: root.s1; toColor: root.s2 }
        Seg {
            color: root.s2
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Control center"
            onClicked: Visibility.toggle("control", root.screen)
            BarText {
                text: "󰒓"
            }
        }
        Slant { down: false; fromColor: root.s2; toColor: root.acc }
        Seg {
            color: root.acc
            topRightRadius: 10
            bottomRightRadius: 10
            leftPad: 6
            rightPad: 12
            interactive: true
            Accessible.role: Accessible.Button
            Accessible.name: "Power"
            onClicked: Visibility.toggle("power", root.screen)
            BarText {
                text: "⏻"
                color: root.ink
            }
        }
    }
}
