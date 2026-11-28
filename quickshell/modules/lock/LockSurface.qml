import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.UPower
import qs.services
import qs.components

// One lock screen per monitor: blurred wallpaper, date, stacked clock,
// avatar and name, password field, now playing and battery.
WlSessionLockSurface {
    id: root

    color: "black"

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    Image {
        id: wall
        anchors.fill: parent
        source: `file://${Quickshell.env("HOME")}/.cache/hypr/current_wallpaper`
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }
    MultiEffect {
        anchors.fill: parent
        source: wall
        blurEnabled: true
        blur: 1.0
        blurMax: 64
        brightness: -0.35
        saturation: 0.2
        autoPaddingEnabled: false
    }

    ColumnLayout {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -40
        spacing: 0

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 8
            text: Qt.formatDate(clock.date, "dddd  ·  d MMMM").toUpperCase()
            color: Colors.textVariant
            font.pixelSize: 16
            font.letterSpacing: 3
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "hh")
            font.pixelSize: 150
            font.weight: Font.Bold
            lineHeight: 0.8
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "mm")
            font.pixelSize: 150
            font.weight: Font.Bold
            lineHeight: 0.8
            color: Colors.primary
        }

        // Avatar and name
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 36
            spacing: 12
            ClippingRectangle {
                implicitWidth: 44
                implicitHeight: 44
                radius: 22
                color: Colors.primaryContainer
                Image {
                    id: face
                    anchors.fill: parent
                    source: Profile.avatar
                    cache: false
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 128
                    visible: status === Image.Ready
                }
                Icon {
                    anchors.centerIn: parent
                    visible: face.status !== Image.Ready
                    text: "󰀄"
                    font.pixelSize: 24
                    color: Colors.textOnPrimaryContainer
                }
            }
            StyledText {
                text: `Welcome back, ${Profile.name}`
                color: Colors.textVariant
            }
        }

        // Password
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 16
            implicitWidth: 360
            implicitHeight: 56
            radius: height / 2
            color: Colors.alpha(Colors.surfaceContainer, 0.75)
            border.width: 2
            border.color: Lock.error !== "" ? Colors.error : Lock.capsLock ? Colors.tertiary : input.activeFocus ? Colors.primary : Colors.alpha(Colors.outline, 0.6)
            Behavior on border.color { CAnim {} }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 22
                anchors.rightMargin: 22
                spacing: 12
                Icon {
                    text: Lock.busy ? "󰔟" : "󰌾"
                    color: Colors.primary
                }
                TextInput {
                    id: input
                    Layout.fillWidth: true
                    focus: true
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    color: Colors.text
                    font.family: Style.font
                    font.pixelSize: 18
                    clip: true
                    enabled: !Lock.busy
                    Accessible.role: Accessible.EditableText
                    Accessible.name: "Password"
                    Component.onCompleted: forceActiveFocus()
                    onAccepted: {
                        Lock.submit(text);
                        text = "";
                    }
                    onTextChanged: if (text !== "")
                        Lock.error = ""

                    StyledText {
                        anchors.fill: parent
                        visible: input.text === ""
                        text: Lock.error !== "" ? `${Lock.error}${Lock.attempts > 0 ? `  ·  ${Lock.attempts} failed` : ""}` : Lock.busy ? "Checking…" : "Enter password"
                        color: Lock.error !== "" ? Colors.error : Colors.outline
                        font.pixelSize: 16
                    }
                }
            }
        }

        // Caps Lock warning; keeps its space so the layout doesn't jump.
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 10
            opacity: Lock.capsLock ? 1 : 0
            text: "󰘲  Caps Lock is on"
            color: Colors.tertiary
            font.pixelSize: 14
        }
    }

    // Bottom corners: now playing, battery
    // Now playing with controls (shown while any player exists, paused included).
    RowLayout {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 32
        visible: Players.active !== null
        spacing: 6
        IconButton {
            icon: "󰒮"
            label: "Previous track"
            fg: Colors.text
            enabled: Players.active?.canGoPrevious ?? false
            onClicked: Players.active.previous()
        }
        IconButton {
            icon: Players.active?.isPlaying ? "󰏤" : "󰐊"
            label: "Play or pause"
            active: true
            onClicked: Players.active.togglePlaying()
        }
        IconButton {
            icon: "󰒭"
            label: "Next track"
            fg: Colors.text
            enabled: Players.active?.canGoNext ?? false
            onClicked: Players.active.next()
        }
        StyledText {
            Layout.leftMargin: 8
            Layout.maximumWidth: root.width / 2 - 200
            text: [Players.active?.trackTitle, Players.active?.trackArtist].filter(s => s).join(" — ")
            color: Colors.textVariant
            elide: Text.ElideRight
        }
    }
    StyledText {
        readonly property var bat: UPower.displayDevice
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 40
        visible: bat?.isLaptopBattery ?? false
        text: `${bat?.state === UPowerDeviceState.Charging ? "󰂄" : "󰁹"}  ${Math.round((bat?.percentage ?? 0) * 100)}%`
        color: Colors.textVariant
    }
}
