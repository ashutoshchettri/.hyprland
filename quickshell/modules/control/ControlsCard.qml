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
            Layout.columnSpan: 2
            icon: "󰅶"
            label: Idle.awake ? "Keeping awake" : "Keep awake"
            on: Idle.awake
            onClicked: Idle.awake = !Idle.awake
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
