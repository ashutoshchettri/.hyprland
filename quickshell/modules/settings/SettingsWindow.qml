import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Networking
import qs.services
import qs.components

// Settings as a normal window: a list of sections on the left, the selected
// section on the right. Opened from the bar's gear (Visibility.settingsOpen).
FloatingWindow {
    id: win

    property int page: 0
    readonly property var sections: [
        { icon: "󰤨", label: "Network" },
        { icon: "󰂯", label: "Bluetooth" },
        { icon: "󰕾", label: "Sound" },
        { icon: "󰃠", label: "Display" },
        { icon: "󰁹", label: "Power" },
        { icon: "󰄜", label: "Devices" }
    ]

    title: "Settings"
    visible: Visibility.settingsOpen
    onVisibleChanged: Visibility.settingsOpen = visible
    implicitWidth: 960
    implicitHeight: 640
    color: Colors.surface

    // A rounded group of settings rows (Material 3 Expressive grouped list).
    component Group: Rectangle {
        default property alias rows: column.data
        Layout.fillWidth: true
        implicitHeight: column.implicitHeight
        radius: Style.shapeXL
        color: Colors.surfaceContainerHigh
        ColumnLayout {
            id: column
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 0
        }
    }

    // One row: name and hint on the left, control on the right, hairline above all but the first.
    component Line: Item {
        id: line
        property string label
        property string hint
        default property alias control: slot.data
        Layout.fillWidth: true
        implicitHeight: 68
        Rectangle {
            visible: line.y > 0
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            height: 1
            color: Colors.surfaceContainerHighest
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            spacing: 16
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                StyledText {
                    Layout.fillWidth: true
                    text: line.label
                    font.pixelSize: Style.textBody + 2
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    visible: line.hint !== ""
                    text: line.hint
                    font.pixelSize: Style.textLabel + 1
                    color: Colors.textVariant
                    elide: Text.ElideRight
                }
            }
            RowLayout {
                id: slot
                spacing: 8
            }
        }
    }

    // A page: large headline, then its content.
    component Page: ColumnLayout {
        property string heading
        default property alias content: body.data
        spacing: 24
        StyledText {
            Layout.topMargin: 8
            text: parent.heading
            font.pixelSize: Style.textHeadline
        }
        ColumnLayout {
            id: body
            Layout.fillWidth: true
            spacing: 16
        }
        Item {
            Layout.fillHeight: true
        }
    }

    // A click anywhere outside the window closes it.
    HyprlandFocusGrab {
        windows: [win]
        active: win.visible
        onCleared: {
            Visibility.settingsClearedAt = Date.now();
            Visibility.settingsOpen = false;
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: Visibility.settingsOpen = false
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ---------- left: sections (navigation drawer) ----------
        ColumnLayout {
            Layout.fillWidth: false // nested layouts fill by default
            Layout.fillHeight: true
            Layout.preferredWidth: 288
            Layout.margins: 16
            spacing: 4
            StyledText {
                Layout.leftMargin: 16
                Layout.topMargin: 12
                Layout.bottomMargin: 20
                text: "Settings"
                font.pixelSize: Style.textHeadline
            }
            Repeater {
                model: win.sections
                delegate: Rectangle {
                    id: item
                    required property var modelData
                    required property int index
                    readonly property bool active: win.page === index
                    Layout.fillWidth: true
                    implicitHeight: 56
                    radius: height / 2
                    color: active ? Colors.secondaryContainer : "transparent"
                    Behavior on color { CAnim {} }
                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData.label
                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: Colors.text
                        opacity: itemMouse.pressed ? Style.statePress : itemMouse.containsMouse ? Style.stateHover : 0
                        Behavior on opacity { Anim { duration: Style.animFast } }
                    }
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        spacing: 14
                        Icon {
                            Layout.preferredWidth: 28
                            text: item.modelData.icon
                            font.pixelSize: 22
                            color: item.active ? Colors.textOnSecondaryContainer : Colors.textVariant
                        }
                        StyledText {
                            Layout.fillWidth: true
                            text: item.modelData.label
                            font.pixelSize: Style.textBody + 2
                            color: item.active ? Colors.textOnSecondaryContainer : Colors.text
                        }
                    }
                    MouseArea {
                        id: itemMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.page = item.index
                    }
                }
            }
            Item {
                Layout.fillHeight: true
            }
        }

        // ---------- right: the selected section, in a large rounded pane ----------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: 12
            Layout.bottomMargin: 12
            Layout.rightMargin: 12
            radius: Style.shapeXL + 8
            color: Colors.surfaceContainer

            StackLayout {
                anchors.fill: parent
                anchors.margins: 32
                currentIndex: win.page

                NetworkPage {
                    active: win.visible && win.page === 0
                }
                BluetoothPage {
                    active: win.visible && win.page === 1
                }

                Page {
                    heading: "Sound"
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
                    Group {
                        Line {
                            label: "Mute output"
                            M3Switch {
                                checked: Audio.muted
                                onToggled: Audio.toggleMute()
                            }
                        }
                        Line {
                            label: "Mute microphone"
                            M3Switch {
                                checked: Audio.micMuted
                                onToggled: Audio.toggleMic()
                            }
                        }
                    }
                    Group {
                        visible: Audio.sinks.length > 1
                        Line {
                            label: "Output device"
                            Repeater {
                                model: Audio.sinks
                                delegate: Rectangle {
                                    id: sink
                                    required property var modelData
                                    readonly property bool active: Audio.sink === modelData
                                    implicitHeight: 36
                                    implicitWidth: sinkText.implicitWidth + 32
                                    radius: height / 2
                                    color: active ? Colors.secondaryContainer : "transparent"
                                    border.width: active ? 0 : 1
                                    border.color: Colors.outline
                                    StyledText {
                                        id: sinkText
                                        anchors.centerIn: parent
                                        text: sink.modelData.nickname || sink.modelData.description
                                        font.pixelSize: Style.textBody
                                        color: sink.active ? Colors.textOnSecondaryContainer : Colors.text
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Audio.setOutput(sink.modelData)
                                    }
                                }
                            }
                        }
                    }
                    Repeater {
                        model: Audio.streams
                        delegate: ColumnLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 6
                            StyledText {
                                Layout.leftMargin: 8
                                text: Audio.appName(modelData)
                                font.pixelSize: Style.textLabel + 1
                                color: Colors.textVariant
                            }
                            Slider {
                                Layout.fillWidth: true
                                label: `${Audio.appName(modelData)} volume`
                                icon: modelData.audio?.muted ? "󰖁" : "󰝚"
                                value: modelData.audio?.volume ?? 0
                                onMoved: v => {
                                    if (modelData.audio)
                                        modelData.audio.volume = v;
                                }
                            }
                        }
                    }
                }

                Page {
                    heading: "Display"
                    Slider {
                        Layout.fillWidth: true
                        visible: Brightness.available
                        label: "Brightness"
                        icon: "󰃠"
                        value: Brightness.value
                        onMoved: v => Brightness.set(v)
                    }
                    Group {
                        Line {
                            label: "Night light"
                            hint: "Warmer colors in the evening"
                            M3Switch {
                                checked: NightLight.on
                                onToggled: NightLight.on = !NightLight.on
                            }
                        }
                        Line {
                            label: "Keep awake"
                            hint: "Stop the screen locking and sleeping"
                            M3Switch {
                                checked: Idle.awake
                                onToggled: Idle.awake = !Idle.awake
                            }
                        }
                        Line {
                            label: "Silent notifications"
                            M3Switch {
                                checked: Notifs.dnd
                                onToggled: Notifs.dnd = !Notifs.dnd
                            }
                        }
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

                Page {
                    heading: "Power"
                    StyledText {
                        visible: !PowerProfile.available
                        text: "Power profiles need tlp-pd or power-profiles-daemon running."
                        color: Colors.textVariant
                    }
                    // Connected button group: the selected button morphs into a full pill.
                    RowLayout {
                        Layout.fillWidth: true
                        visible: PowerProfile.available
                        spacing: 4
                        Repeater {
                            model: [
                                { id: "power-saver", icon: "󰌪", label: "Saver" },
                                { id: "balanced", icon: "󰾅", label: "Balanced" },
                                { id: "performance", icon: "󰓅", label: "Boost" }
                            ]
                            delegate: Rectangle {
                                id: prof
                                required property var modelData
                                required property int index
                                readonly property bool active: PowerProfile.profile === modelData.id
                                readonly property real full: height / 2
                                property real inner: active ? full : Style.shapeS
                                Layout.fillWidth: true
                                implicitHeight: 64
                                topLeftRadius: index === 0 ? full : inner
                                bottomLeftRadius: topLeftRadius
                                topRightRadius: index === 2 ? full : inner
                                bottomRightRadius: topRightRadius
                                color: active ? Colors.primary : Colors.secondaryContainer
                                Behavior on inner {
                                    NumberAnimation { duration: Style.anim; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.spring }
                                }
                                Behavior on color { CAnim {} }
                                Accessible.role: Accessible.RadioButton
                                Accessible.name: modelData.label
                                Accessible.checked: active
                                Rectangle {
                                    anchors.fill: parent
                                    topLeftRadius: parent.topLeftRadius
                                    bottomLeftRadius: parent.bottomLeftRadius
                                    topRightRadius: parent.topRightRadius
                                    bottomRightRadius: parent.bottomRightRadius
                                    color: prof.active ? Colors.textOnPrimary : Colors.text
                                    opacity: profMouse.pressed ? Style.statePress : profMouse.containsMouse ? Style.stateHover : 0
                                }
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 2
                                    Icon {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: prof.modelData.icon
                                        color: prof.active ? Colors.textOnPrimary : Colors.textOnSecondaryContainer
                                    }
                                    StyledText {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: prof.modelData.label
                                        font.pixelSize: Style.textLabel + 1
                                        color: prof.active ? Colors.textOnPrimary : Colors.textOnSecondaryContainer
                                    }
                                }
                                MouseArea {
                                    id: profMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: PowerProfile.set(prof.modelData.id)
                                }
                            }
                        }
                    }
                }

                Page {
                    heading: "Devices"
                    Group {
                        Line {
                            visible: Relay.paired
                            label: Relay.phone?.name ?? "Phone"
                            hint: !Relay.connected ? "Not connected" : Relay.battery >= 0 ? `${Relay.battery}%${Relay.charging ? "  ·  charging" : ""}` : "Connected"
                            IconButton {
                                icon: "󰏌"
                                label: "Open the phone panel"
                                onClicked: {
                                    Visibility.settingsOpen = false;
                                    Visibility.toggle("relay");
                                }
                            }
                        }
                        Line {
                            label: "Mouse"
                            hint: MouseBattery.ok ? `${MouseBattery.percent} battery` : "Unavailable"
                        }
                    }
                }
            }
        }
    }
}
