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
    spacing: 12

    // Small lowercase heading with a hairline running to the edge.
    component Section: RowLayout {
        property alias text: label.text
        Layout.fillWidth: true
        Layout.topMargin: 4
        spacing: 10
        StyledText {
            id: label
            font.pixelSize: Style.px(12)
            color: Colors.textVariant
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Colors.surfaceContainerHighest
        }
    }

    // Level meter: a row of small cells you click or drag. The icon can act (mute).
    component Meter: RowLayout {
        id: meter
        property real value: 0
        property string icon
        property string label
        property string caption
        property bool iconActive: false
        signal moved(real value)
        signal iconClicked

        function clamp(v) {
            return Math.max(0, Math.min(1, v));
        }

        Layout.fillWidth: true
        spacing: 12
        Accessible.role: Accessible.Slider
        Accessible.name: label

        Icon {
            Layout.preferredWidth: 22
            horizontalAlignment: Text.AlignHCenter
            text: meter.icon
            color: meter.iconActive ? Colors.primary : Colors.textVariant
            MouseArea {
                anchors.fill: parent
                enabled: meter.iconActive || meter.icon !== ""
                cursorShape: Qt.PointingHandCursor
                onClicked: meter.iconClicked()
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3
            StyledText {
                visible: meter.caption !== ""
                text: meter.caption
                font.pixelSize: Style.px(11)
                color: Colors.textVariant
            }
            Item {
                id: bar
                readonly property int cells: 26
                readonly property int gap: 3
                Layout.fillWidth: true
                implicitHeight: 22
                Row {
                    anchors.fill: parent
                    spacing: bar.gap
                    Repeater {
                        model: bar.cells
                        delegate: Rectangle {
                            required property int index
                            width: (bar.width - (bar.cells - 1) * bar.gap) / bar.cells
                            height: bar.height
                            radius: 3
                            color: index < Math.round(meter.clamp(meter.value) * bar.cells) ? Colors.primary : Colors.surfaceContainerHighest
                            Behavior on color { CAnim {} }
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onPressed: e => meter.moved(meter.clamp(e.x / width))
                    onPositionChanged: e => {
                        if (pressed)
                            meter.moved(meter.clamp(e.x / width));
                    }
                    onWheel: e => meter.moved(meter.clamp(meter.value + (e.angleDelta.y > 0 ? 0.05 : -0.05)))
                }
            }
        }
        StyledText {
            Layout.preferredWidth: 38
            horizontalAlignment: Text.AlignRight
            text: `${Math.round(meter.value * 100)}%`
            font.pixelSize: Style.px(12)
        }
    }

    // Switch: name and status on the left, an indicator light on the right.
    component Switch: Rectangle {
        id: sw
        property string label
        property string status
        property bool on: false
        property bool interactive: true // false for read-only rows
        property real level: -1 // 0..1 draws a thin level line along the bottom; -1 hides it
        signal clicked
        signal wheel(var wheel)

        Layout.fillWidth: true
        implicitHeight: 52
        radius: Style.radius
        color: on ? Colors.alpha(Colors.primary, 0.12) : swMouse.containsMouse ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh
        border.width: 1
        border.color: on ? Colors.alpha(Colors.primary, 0.55) : "transparent"
        opacity: enabled ? 1 : 0.55
        Behavior on color { CAnim {} }
        Behavior on border.color { CAnim {} }
        Accessible.role: Accessible.CheckBox
        Accessible.name: label
        Accessible.checked: on

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 8
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                StyledText {
                    Layout.fillWidth: true
                    text: sw.label
                    font.pixelSize: Style.px(14)
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    visible: sw.status !== ""
                    text: sw.status
                    font.pixelSize: Style.px(11)
                    color: Colors.textVariant
                    elide: Text.ElideRight
                }
            }
            Item {
                implicitWidth: 18
                implicitHeight: 18
                Rectangle {
                    anchors.centerIn: parent
                    width: 18
                    height: 18
                    radius: 9
                    color: Colors.alpha(Colors.primary, sw.on ? 0.25 : 0)
                    Behavior on color { CAnim {} }
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 8
                    height: 8
                    radius: 4
                    color: sw.on ? Colors.primary : Colors.outline
                    Behavior on color { CAnim {} }
                }
            }
        }
        Rectangle {
            visible: sw.level >= 0
            x: 14
            y: sw.height - 7
            width: Math.max(0, (sw.width - 28) * sw.level)
            height: 2
            radius: 1
            color: sw.on ? Colors.primary : Colors.outline
            Behavior on width {
                Anim { duration: Style.animFast }
            }
        }
        MouseArea {
            id: swMouse
            anchors.fill: parent
            enabled: sw.interactive
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: sw.clicked()
            onWheel: e => sw.wheel(e)
        }
    }

    Section {
        text: "brightness"
    }
    Meter {
        visible: Brightness.available
        label: "Brightness"
        icon: "󰃠"
        value: Brightness.value
        onMoved: v => Brightness.set(v)
    }

    Section {
        text: "switches"
    }
    GridLayout {
        Layout.fillWidth: true
        columns: 2
        rowSpacing: 8
        columnSpacing: 8
        uniformCellWidths: true

        Switch {
            label: "Volume"
            status: Audio.muted ? "muted" : `${Math.round(Audio.volume * 100)}%`
            level: Audio.volume
            on: !Audio.muted
            onClicked: Audio.toggleMute()
            onWheel: e => Audio.setVolume(Audio.volume + (e.angleDelta.y > 0 ? 0.05 : -0.05))
        }
        Switch {
            label: "Microphone"
            status: Audio.micMuted ? "muted" : `${Math.round(Audio.micVolume * 100)}%`
            level: Audio.micVolume
            on: !Audio.micMuted
            onClicked: Audio.toggleMic()
            onWheel: e => Audio.setMicVolume(Audio.micVolume + (e.angleDelta.y > 0 ? 0.05 : -0.05))
        }
        Switch {
            label: "Wi-Fi"
            status: !Networking.wifiEnabled ? "off" : root.wifiName || "on"
            on: Networking.wifiEnabled
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        Switch {
            label: "Bluetooth"
            status: !(root.adapter?.enabled ?? false) ? "off" : root.btConnected > 0 ? `${root.btConnected} connected` : "on"
            enabled: root.adapter !== null
            on: root.adapter?.enabled ?? false
            onClicked: root.adapter.enabled = !root.adapter.enabled
        }
        Switch {
            label: "Silent"
            status: Notifs.dnd ? "notifications muted" : "off"
            on: Notifs.dnd
            onClicked: Notifs.dnd = !Notifs.dnd
        }
        Switch {
            label: "Night light"
            status: NightLight.on ? "on" : "off"
            on: NightLight.on
            onClicked: NightLight.on = !NightLight.on
        }
        Switch {
            label: "Record"
            status: Recorder.recording ? Recorder.clock : "screen"
            on: Recorder.recording
            onClicked: Recorder.toggle()
        }
        Switch {
            label: "Keep awake"
            status: Idle.awake ? "on" : "off"
            on: Idle.awake
            onClicked: Idle.awake = !Idle.awake
        }
        Switch {
            label: "Clipboard"
            status: "history"
            onClicked: Visibility.toggleLauncher("clipboard")
        }
        // The phone Relay is paired with: battery while connected; opens the Relay panel.
        Switch {
            visible: Relay.paired
            label: "Phone"
            status: !Relay.connected ? "not connected" : Relay.battery >= 0 ? `${Relay.battery}%${Relay.charging ? " · charging" : ""}` : "connected"
            on: Relay.connected
            onClicked: Visibility.toggle("relay")
        }
        Switch {
            label: "Mouse"
            status: MouseBattery.ok ? MouseBattery.percent : "unavailable"
            on: MouseBattery.ok
            interactive: false
        }
    }

    // Power profile: a sliding highlight over three stops, shown once tlp-pd (or power-profiles-daemon) runs.
    Section {
        visible: PowerProfile.available
        text: "power"
    }
    Rectangle {
        id: profile
        readonly property var stops: [
            { id: "power-saver", icon: "󰌪", label: "saver" },
            { id: "balanced", icon: "󰾅", label: "balanced" },
            { id: "performance", icon: "󰓅", label: "boost" }
        ]
        readonly property int current: Math.max(0, stops.findIndex(x => x.id === PowerProfile.profile))
        Layout.fillWidth: true
        visible: PowerProfile.available
        implicitHeight: 40
        radius: Style.radius
        color: Colors.surfaceContainerHigh

        Rectangle {
            x: 3 + profile.current * (profile.width - 6) / 3
            y: 3
            width: (profile.width - 6) / 3
            height: profile.height - 6
            radius: 8
            color: Colors.primary
            Behavior on x {
                Anim { duration: Style.anim }
            }
        }
        Row {
            anchors.fill: parent
            anchors.margins: 3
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
                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Icon {
                            text: stop.modelData.icon
                            font.pixelSize: Style.px(15)
                            color: stop.active ? Colors.textOnPrimary : Colors.textVariant
                        }
                        StyledText {
                            text: stop.modelData.label
                            font.pixelSize: Style.px(13)
                            color: stop.active ? Colors.textOnPrimary : Colors.text
                        }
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
        text: "output"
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
                radius: 8
                color: active ? Colors.alpha(Colors.primary, 0.12) : chipMouse.containsMouse ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh
                border.width: 1
                border.color: active ? Colors.alpha(Colors.primary, 0.55) : "transparent"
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
        text: "apps"
    }
    Repeater {
        model: Audio.streams
        delegate: Meter {
            id: app
            required property var modelData
            label: `${Audio.appName(modelData)} volume`
            caption: Audio.appName(modelData)
            icon: modelData.audio?.muted ? "󰖁" : "󰝚"
            value: modelData.audio?.volume ?? 0
            onMoved: v => {
                if (modelData.audio)
                    modelData.audio.volume = v;
            }
        }
    }

    Meter {
        visible: NightLight.on
        label: "Night light warmth"
        caption: "night light warmth"
        icon: "󰖔"
        value: (NightLight.maxTemp - NightLight.temperature) / (NightLight.maxTemp - NightLight.minTemp)
        onMoved: v => NightLight.setFraction(v)
    }
}
