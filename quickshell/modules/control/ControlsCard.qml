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
    spacing: 12

    // Section title (DESIGN.md §6).
    component Section: StyledText {
        Layout.topMargin: 8
        Layout.leftMargin: 4
        font.pixelSize: Style.textTitle
    }

    // Flat list row: icon in a soft octagon badge (filled while on), name and status.
    component Toggle: Rectangle {
        id: row
        property string icon
        property string label
        property string status
        property bool on: false
        property bool toggle: true // false: an action or a read-only value
        readonly property bool lit: toggle && on
        property bool interactive: true
        signal clicked

        Layout.fillWidth: true
        implicitHeight: 56
        radius: height / 2
        color: Colors.alpha(Colors.text, area.containsMouse ? Style.stateHover : 0)
        opacity: enabled ? 1 : 0.55
        Behavior on color { CAnim {} }
        Accessible.role: toggle ? Accessible.CheckBox : Accessible.Button
        Accessible.name: label
        Accessible.checked: on
        Accessible.onPressAction: row.clicked()

        MouseArea {
            id: area
            anchors.fill: parent
            enabled: row.interactive
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: row.clicked()
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            spacing: 16
            SoftOctagon {
                color: row.lit ? Colors.primary : Colors.alpha(Colors.primary, 0.12)
                Icon {
                    anchors.centerIn: parent
                    text: row.icon
                    color: row.lit ? Colors.textOnPrimary : Colors.primary
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                StyledText {
                    Layout.fillWidth: true
                    text: row.label
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    visible: row.status !== ""
                    text: row.status
                    font.pixelSize: Style.textLabel
                    color: Colors.textVariant
                    elide: Text.ElideRight
                }
            }
        }
    }

    // Hero: the paired phone (Elara Link). Opens its panel.
    Rectangle {
        visible: Relay.paired
        Layout.fillWidth: true
        implicitHeight: 112
        radius: Style.radiusPanel
        color: Settings.dark ? Colors.tertiary : Colors.tertiaryContainer
        readonly property color ink: Settings.dark ? Colors.textOnTertiary : Colors.text
        Accessible.role: Accessible.Button
        Accessible.name: "Phone"

        Column {
            x: 24
            anchors.verticalCenter: parent.verticalCenter
            StyledText {
                text: Relay.connected ? (Relay.charging ? "Phone · charging" : "Phone · connected") : "Phone"
                font.pixelSize: Style.textBody
                color: parent.parent.ink
            }
            StyledText {
                text: !Relay.connected ? "Not connected" : Relay.battery >= 0 ? `${Relay.battery}%` : "Connected"
                font.pixelSize: Style.textHeadline
                color: parent.parent.ink
            }
        }
        SoftOctagon {
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 80
            implicitHeight: 80
            color: Colors.alpha(Colors.tertiaryContainer, 0.35)
            Icon {
                anchors.centerIn: parent
                text: "󰄜"
                font.pixelSize: Style.px(32)
                color: parent.parent.ink
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Visibility.toggle("relay")
        }
    }

    Slider {
        Layout.fillWidth: true
        visible: Brightness.available
        label: "Brightness"
        icon: "󰃠"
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
        icon: Audio.micMuted ? "󰍭" : "󰍬"
        value: Audio.micVolume
        onMoved: v => Audio.setMicVolume(v)
    }

    Section {
        text: "Switches"
    }
    GridLayout {
        Layout.fillWidth: true
        columns: 2
        rowSpacing: 0
        columnSpacing: 12
        uniformCellWidths: true

        Toggle {
            icon: "󰖩"
            label: "Wi-Fi"
            status: !Networking.wifiEnabled ? "Off" : root.wifiName || "On"
            on: Networking.wifiEnabled
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        Toggle {
            icon: "󰂯"
            label: "Bluetooth"
            status: !(root.adapter?.enabled ?? false) ? "Off" : root.btConnected > 0 ? `${root.btConnected} connected` : "On"
            enabled: root.adapter !== null
            on: root.adapter?.enabled ?? false
            onClicked: root.adapter.enabled = !root.adapter.enabled
        }
        Toggle {
            icon: Audio.icon
            label: "Sound"
            status: Audio.muted ? "Muted" : "On"
            on: !Audio.muted
            onClicked: Audio.toggleMute()
        }
        Toggle {
            icon: "󰍬"
            label: "Mic"
            status: Audio.micMuted ? "Muted" : "On"
            on: !Audio.micMuted
            onClicked: Audio.toggleMic()
        }
        Toggle {
            icon: "󰂛"
            label: "Silent"
            status: Notifs.dnd ? "Muted" : "Off"
            on: Notifs.dnd
            onClicked: Notifs.dnd = !Notifs.dnd
        }
        Toggle {
            icon: "󰖔"
            label: "Night light"
            status: NightLight.on ? "On" : "Off"
            on: NightLight.on
            onClicked: NightLight.on = !NightLight.on
        }
        Toggle {
            icon: "󰻂"
            label: "Record"
            status: Recorder.recording ? Recorder.clock : "Screen"
            on: Recorder.recording
            onClicked: Recorder.toggle()
        }
        Toggle {
            icon: "󰅶"
            label: "Keep awake"
            status: Idle.awake ? "On" : "Off"
            on: Idle.awake
            onClicked: Idle.awake = !Idle.awake
        }
        Toggle {
            icon: "󰅍"
            label: "Clipboard"
            status: "History"
            toggle: false
            onClicked: Visibility.toggleLauncher("clipboard")
        }
        Toggle {
            icon: "󰍽"
            label: "Mouse"
            status: MouseBattery.ok ? MouseBattery.percent : "Unavailable"
            toggle: false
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
    Section {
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
                        text: /bluez|bluetooth/i.test(chip.modelData.name) ? "󰋋" : "󰓃"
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
    Section {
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
                icon: app.modelData.audio?.muted ? "󰖁" : "󰝚"
                value: app.modelData.audio?.volume ?? 0
                onMoved: v => {
                    if (app.modelData.audio)
                        app.modelData.audio.volume = v;
                }
            }
        }
    }

    Section {
        visible: NightLight.on
        text: "Night light warmth"
    }
    Slider {
        Layout.fillWidth: true
        visible: NightLight.on
        label: "Night light warmth"
        icon: "󰖔"
        value: (NightLight.maxTemp - NightLight.temperature) / (NightLight.maxTemp - NightLight.minTemp)
        onMoved: v => NightLight.setFraction(v)
    }
}
