import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.UPower
import qs.services
import qs.components
import qs.modules.dashboard

// One lock screen per monitor, using the whole screen:
// left, a large clock anchored to the bottom with date and greeting;
// right, a column with avatar, name and password, then weather and media
// (the dashboard's cards); top-right, battery / Wi-Fi / Bluetooth status.
// Authentication is unchanged: Enter hands the text to Lock.submit (PAM).
WlSessionLockSurface {
    id: root

    color: "black"

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
    // "hh" is only 12-hour when AP is in the same format string.
    readonly property var time: Qt.formatDateTime(clock.date, "hh mm AP").split(" ")
    readonly property int hour: clock.date.getHours()

    // Background: wallpaper, heavily blurred and dimmed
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
        brightness: -0.4
        saturation: 0.2
        autoPaddingEnabled: false
    }
    // Soft shade on the left so the big clock reads on bright wallpapers
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.35) }
            GradientStop { position: 0.6; color: Qt.rgba(0, 0, 0, 0.0) }
        }
    }

    // ---------- top-right: status ----------
    RowLayout {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 36
        spacing: 22

        StyledText {
            readonly property var dev: Networking.devices.values.find(d => d.connected) ?? null
            text: !dev ? "󰖪" : dev.type === DeviceType.Wired ? "󰈀" : "󰤨"
            color: Colors.text
            font.pixelSize: 18
        }
        StyledText {
            visible: Bluetooth.defaultAdapter?.enabled ?? false
            text: Bluetooth.devices.values.some(d => d.connected) ? "󰂱" : "󰂯"
            color: Colors.text
            font.pixelSize: 18
        }
        StyledText {
            readonly property var bat: UPower.displayDevice
            visible: bat?.isLaptopBattery ?? false
            text: `${bat?.state === UPowerDeviceState.Charging ? "󰂄" : "󰁹"}  ${Math.round((bat?.percentage ?? 0) * 100)}%`
            color: Colors.text
            font.pixelSize: 16
        }
    }

    // ---------- left: clock ----------
    ColumnLayout {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 96
        anchors.bottomMargin: 88
        spacing: 0

        StyledText {
            text: `${root.hour < 5 ? "Good night" : root.hour < 12 ? "Good morning" : root.hour < 18 ? "Good afternoon" : "Good evening"}, ${Profile.name}`
            color: Colors.textVariant
            font.pixelSize: 22
        }
        RowLayout {
            spacing: 0
            StyledText {
                text: root.time[0]
                font.pixelSize: 220
                font.weight: Font.Bold
            }
            StyledText {
                text: ":"
                font.pixelSize: 220
                font.weight: Font.Bold
                color: Colors.alpha(Colors.text, 0.5)
            }
            StyledText {
                text: root.time[1]
                font.pixelSize: 220
                font.weight: Font.Bold
                color: Colors.primary
            }
            StyledText {
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: 46
                Layout.leftMargin: 14
                text: root.time[2] ?? ""
                font.pixelSize: 34
                font.weight: Font.DemiBold
                color: Colors.primary
            }
        }
        StyledText {
            Layout.topMargin: -12
            text: Qt.formatDate(clock.date, "dddd, d MMMM yyyy")
            font.pixelSize: 26
            color: Colors.text
        }
    }

    // ---------- right: login, weather, media ----------
    ColumnLayout {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.rightMargin: 96
        width: 420
        spacing: 16

        // Login card
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: login.implicitHeight + 48
            radius: Style.radius
            color: Colors.alpha(Colors.surface, 0.6)
            border.width: 1
            border.color: Colors.alpha(Colors.outline, 0.3)

            ColumnLayout {
                id: login
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                RowLayout {
                    spacing: 16
                    ClippingRectangle {
                        implicitWidth: 64
                        implicitHeight: 64
                        radius: 32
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
                            font.pixelSize: 34
                            color: Colors.textOnPrimaryContainer
                        }
                    }
                    ColumnLayout {
                        spacing: 0
                        StyledText {
                            text: Profile.name
                            font.pixelSize: 22
                            font.weight: Font.Bold
                        }
                        StyledText {
                            text: "Locked"
                            color: Colors.textVariant
                            font.pixelSize: 14
                        }
                    }
                }

                // Password
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 54
                    radius: height / 2
                    color: Colors.alpha(Colors.surfaceContainer, 0.8)
                    border.width: 2
                    border.color: Lock.error !== "" ? Colors.error : Lock.capsLock ? Colors.tertiary : input.activeFocus ? Colors.primary : Colors.alpha(Colors.outline, 0.6)
                    Behavior on border.color { CAnim {} }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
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

                StyledText {
                    Layout.leftMargin: 6
                    visible: Lock.capsLock
                    text: "󰘲  Caps Lock is on"
                    color: Colors.tertiary
                    font.pixelSize: 14
                }
            }
        }

        WeatherCard {
            Layout.fillWidth: true
            Layout.preferredHeight: 130
        }

        MediaCard {
            Layout.fillWidth: true
            Layout.preferredHeight: 260
            visible: Players.active !== null
        }
    }
}
