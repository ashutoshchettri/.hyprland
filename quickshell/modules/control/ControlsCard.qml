import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.services
import qs.components

Card {
    id: root

    component Toggle: Rectangle {
        id: toggle
        property string icon
        property string label
        property bool on: false
        signal clicked

        Layout.fillWidth: true
        implicitHeight: 55
        radius: Style.radiusSmall
        color: on ? Colors.primaryContainer : mouse.containsMouse ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh
        Behavior on color { CAnim {} }
        Accessible.role: Accessible.CheckBox
        Accessible.name: label
        Accessible.checked: on

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 10
            Icon {
                text: toggle.icon
                color: toggle.on ? Colors.textOnPrimaryContainer : Colors.textVariant
            }
            StyledText {
                Layout.fillWidth: true
                text: toggle.label
                color: toggle.on ? Colors.textOnPrimaryContainer : Colors.text
                elide: Text.ElideRight
            }
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: toggle.clicked()
        }
    }

    readonly property var adapter: Bluetooth.defaultAdapter

    implicitWidth: 390

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        rowSpacing: 8
        columnSpacing: 8

        Toggle {
            icon: "󰤨"
            label: "Wi-Fi"
            on: Networking.wifiEnabled
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        Toggle {
            icon: "󰂯"
            label: "Bluetooth"
            enabled: root.adapter !== null
            on: root.adapter?.enabled ?? false
            onClicked: root.adapter.enabled = !root.adapter.enabled
        }
        Toggle {
            icon: "󰂛"
            label: "Silent"
            on: Notifs.dnd
            onClicked: Notifs.dnd = !Notifs.dnd
        }
        Toggle {
            icon: Audio.micMuted ? "󰍭" : "󰍬"
            label: "Mic"
            on: !Audio.micMuted
            onClicked: Audio.toggleMic()
        }
        Toggle {
            icon: "󰖔"
            label: "Night light"
            on: NightLight.on
            onClicked: NightLight.on = !NightLight.on
        }
        Toggle {
            icon: Recorder.recording ? "󰻃" : "󰑋"
            label: Recorder.recording ? `Stop  ${Recorder.clock}` : "Record"
            on: Recorder.recording
            onClicked: Recorder.toggle()
        }
        Toggle {
            icon: "󰅶"
            label: Idle.awake ? "Keeping awake" : "Keep awake"
            on: Idle.awake
            onClicked: Idle.awake = !Idle.awake
        }
        Toggle {
            icon: "󰎈"
            label: "Visualizer"
            on: Cava.enabled
            onClicked: Cava.enabled = !Cava.enabled
        }
    }

    // Power profile: three segments, shown once tlp-pd (or power-profiles-daemon) runs.
    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4
        visible: PowerProfile.available
        spacing: 6
        Repeater {
            model: [
                { id: "power-saver", icon: "󰌪", label: "Saver" },
                { id: "balanced", icon: "󰾅", label: "Balanced" },
                { id: "performance", icon: "󰓅", label: "Boost" }
            ]
            delegate: Rectangle {
                id: seg
                required property var modelData
                readonly property bool active: PowerProfile.profile === modelData.id
                Layout.fillWidth: true
                implicitHeight: 44
                radius: height / 2
                color: active ? Colors.primary : segMouse.containsMouse ? Colors.alpha(Colors.surfaceContainerHighest, 0.8) : Colors.alpha(Colors.surfaceContainerHigh, 0.8)
                Behavior on color { CAnim {} }
                Accessible.role: Accessible.RadioButton
                Accessible.name: `Power profile: ${modelData.label}`
                Accessible.checked: active
                RowLayout {
                    anchors.centerIn: parent
                    spacing: 6
                    Icon {
                        text: seg.modelData.icon
                        font.pixelSize: 15
                        color: seg.active ? Colors.textOnPrimary : Colors.textVariant
                    }
                    StyledText {
                        text: seg.modelData.label
                        font.pixelSize: 13
                        color: seg.active ? Colors.textOnPrimary : Colors.text
                    }
                }
                MouseArea {
                    id: segMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: PowerProfile.set(seg.modelData.id)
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

    Slider {
        Layout.fillWidth: true
        Layout.topMargin: 4
        label: "Volume"
        icon: Audio.icon
        value: Audio.volume
        onMoved: v => Audio.setVolume(v)
    }
    // Output devices: shown when there is more than one.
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
                implicitHeight: 34
                implicitWidth: chipRow.implicitWidth + 24
                radius: height / 2
                color: active ? Colors.primary : chipMouse.containsMouse ? Colors.alpha(Colors.surfaceContainerHighest, 0.8) : Colors.alpha(Colors.surfaceContainerHigh, 0.8)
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
                        font.pixelSize: 14
                        color: chip.active ? Colors.textOnPrimary : Colors.textVariant
                    }
                    StyledText {
                        text: chip.modelData.nickname || chip.modelData.description
                        font.pixelSize: 13
                        color: chip.active ? Colors.textOnPrimary : Colors.text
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
    Repeater {
        model: Audio.streams
        delegate: ColumnLayout {
            id: app
            required property var modelData
            Layout.fillWidth: true
            spacing: 4
            StyledText {
                Layout.leftMargin: 4
                text: Audio.appName(app.modelData)
                font.pixelSize: 13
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
        visible: NightLight.on
        label: "Night light warmth"
        icon: "󰖔"
        value: (NightLight.maxTemp - NightLight.temperature) / (NightLight.maxTemp - NightLight.minTemp)
        onMoved: v => NightLight.setFraction(v)
    }
}
