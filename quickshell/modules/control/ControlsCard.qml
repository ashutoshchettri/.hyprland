import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.services
import qs.components

Card {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property int btConnected: Bluetooth.devices.values.filter(d => d.connected).length
    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi && d.connected) ?? null
    readonly property string wifiName: wifi?.networks.values.find(n => n.connected)?.name ?? ""

    implicitWidth: 400
    color: "transparent" // flat on the panel
    spacing: 8

    Slider {
        Layout.fillWidth: true
        visible: Brightness.available
        label: "Brightness"
        icon: "brightness_6"
        value: Brightness.value
        onMoved: v => Brightness.set(v)
    }
    Slider {
        Layout.fillWidth: true
        label: "Volume"
        icon: Audio.icon
        value: Audio.volume
        onMoved: v => Audio.setVolume(v)
    }
    Slider {
        Layout.fillWidth: true
        label: "Microphone"
        icon: Audio.micMuted ? "mic_off" : "mic"
        value: Audio.micVolume
        onMoved: v => Audio.setMicVolume(v)
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        rowSpacing: 8
        columnSpacing: 8
        uniformCellWidths: true

        M3Tile {
            icon: "wifi"
            label: "Wi-Fi"
            status: !Networking.wifiEnabled ? "Off" : root.wifiName || "On"
            on: Networking.wifiEnabled
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        M3Tile {
            icon: "bluetooth"
            label: "Bluetooth"
            status: !(root.adapter?.enabled ?? false) ? "Off" : root.btConnected > 0 ? `${root.btConnected} connected` : "On"
            enabled: root.adapter !== null
            on: root.adapter?.enabled ?? false
            onClicked: root.adapter.enabled = !root.adapter.enabled
        }
        M3Tile {
            icon: Audio.icon
            label: "Sound"
            status: Audio.muted ? "Muted" : "On"
            on: !Audio.muted
            onClicked: Audio.toggleMute()
        }
        M3Tile {
            icon: "mic"
            label: "Mic"
            status: Audio.micMuted ? "Muted" : "On"
            on: !Audio.micMuted
            onClicked: Audio.toggleMic()
        }
        M3Tile {
            icon: "notifications_off"
            label: "Silent"
            status: Notifs.dnd ? "Muted" : "Off"
            on: Notifs.dnd
            onClicked: Notifs.dnd = !Notifs.dnd
        }
        M3Tile {
            icon: "bedtime"
            label: "Night light"
            status: NightLight.on ? "On" : "Off"
            on: NightLight.on
            onClicked: NightLight.on = !NightLight.on
        }
        M3Tile {
            icon: "radio_button_checked"
            label: "Record"
            status: Recorder.recording ? Recorder.clock : "Screen"
            on: Recorder.recording
            onClicked: Recorder.toggle()
        }
        M3Tile {
            icon: "coffee"
            label: "Keep awake"
            status: Idle.awake ? "On" : "Off"
            on: Idle.awake
            onClicked: Idle.awake = !Idle.awake
        }
        M3Tile {
            icon: "content_paste"
            label: "Clipboard"
            status: "History"
            onClicked: Visibility.toggleLauncher("clipboard")
        }
        M3Tile {
            icon: "mouse"
            label: "Mouse"
            status: MouseBattery.ok ? MouseBattery.percent : "Unavailable"
            interactive: false
        }
    }

    // Power profile: a sliding pill over three stops, shown once tlp-pd (or power-profiles-daemon) runs.
    Rectangle {
        id: profile
        readonly property var stops: [
            { id: "power-saver", label: "Saver" },
            { id: "balanced", label: "Balanced" },
            { id: "performance", label: "Boost" }
        ]
        readonly property int current: Math.max(0, stops.findIndex(x => x.id === PowerProfile.profile))
        Layout.fillWidth: true
        Layout.topMargin: 4
        visible: PowerProfile.available
        implicitHeight: 48
        radius: height / 2
        color: Colors.surfaceContainer

        Rectangle {
            x: 4 + profile.current * (profile.width - 8) / 3
            y: 4
            width: (profile.width - 8) / 3
            height: profile.height - 8
            radius: height / 2
            color: Colors.secondaryContainer
            Behavior on x {
                Anim { duration: Style.anim }
            }
        }
        Row {
            anchors.fill: parent
            anchors.margins: 4
            Repeater {
                model: profile.stops
                delegate: Item {
                    id: stop
                    required property var modelData
                    required property int index
                    readonly property bool active: profile.current === index
                    width: parent.width / 3
                    height: parent.height
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: `Power profile: ${modelData.label}`
                    Accessible.checked: active
                    StyledText {
                        anchors.centerIn: parent
                        text: stop.modelData.label
                        font.pixelSize: Style.textBody
                        color: stop.active ? Colors.textOnSecondaryContainer : Colors.textVariant
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PowerProfile.set(stop.modelData.id)
                    }
                }
            }
        }
    }
    Connections {
        target: Visibility
        function onControlChanged() {
            if (Visibility.control)
                PowerProfile.refresh();
        }
    }

    // Output devices: shown when there is more than one.
    SectionTitle {
        visible: Audio.sinks.length > 1
        text: "Output"
    }
    Flow {
        Layout.fillWidth: true
        visible: Audio.sinks.length > 1
        spacing: 6
        Repeater {
            model: Audio.sinks
            delegate: Rectangle {
                id: chip
                required property var modelData
                readonly property bool active: Audio.sink === modelData
                implicitHeight: 32
                implicitWidth: chipRow.implicitWidth + 24
                radius: height / 2
                color: active ? Colors.secondaryContainer : chipMouse.containsMouse ? Colors.surfaceContainerHigh : Colors.surfaceContainer
                Behavior on color { CAnim {} }
                Accessible.role: Accessible.RadioButton
                Accessible.name: `Output: ${modelData.description}`
                Accessible.checked: active
                RowLayout {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 6
                    Icon {
                        text: /bluez|bluetooth/i.test(chip.modelData.name) ? "headphones" : "speaker"
                        font.pixelSize: Style.px(14)
                        color: chip.active ? Colors.primary : Colors.textVariant
                    }
                    StyledText {
                        text: chip.modelData.nickname || chip.modelData.description
                        font.pixelSize: Style.px(13)
                    }
                }
                MouseArea {
                    id: chipMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Audio.setOutput(chip.modelData)
                }
            }
        }
    }

    // Per-app volume for whatever is playing.
    SectionTitle {
        visible: Audio.streams.length > 0
        text: "Apps"
    }
    Repeater {
        model: Audio.streams
        delegate: ColumnLayout {
            id: app
            required property var modelData
            Layout.fillWidth: true
            StyledText {
                Layout.leftMargin: 4
                text: Audio.appName(app.modelData)
                font.pixelSize: Style.textLabel
                color: Colors.textVariant
            }
            Slider {
                Layout.fillWidth: true
                label: `${Audio.appName(app.modelData)} volume`
                icon: app.modelData.audio?.muted ? "volume_off" : "music_note"
                value: app.modelData.audio?.volume ?? 0
                onMoved: v => {
                    if (app.modelData.audio)
                        app.modelData.audio.volume = v;
                }
            }
        }
    }

    SectionTitle {
        visible: NightLight.on
        text: "Night light warmth"
    }
    Slider {
        Layout.fillWidth: true
        visible: NightLight.on
        label: "Night light warmth"
        icon: "bedtime"
        value: (NightLight.maxTemp - NightLight.temperature) / (NightLight.maxTemp - NightLight.minTemp)
        onMoved: v => NightLight.setFraction(v)
    }
}
