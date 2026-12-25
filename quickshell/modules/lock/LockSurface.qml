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

// One lock screen per monitor: a grid of tiles (clock, date, weather, now
// playing, login) over the blurred wallpaper, in Elara's colors.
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
    readonly property color dateInk: Settings.dark ? Colors.textOnTertiary : Colors.text

    component Tile: Rectangle {
        radius: Style.radiusPanel
        color: Colors.surfaceContainer
    }

    // Background: wallpaper, heavily blurred and slightly dimmed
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
        brightness: -0.2
        saturation: 0.2
        autoPaddingEnabled: false
    }
    // Loaded by URL: if QtMultimedia is missing, only the video is lost, not the lock screen.
    Loader {
        anchors.fill: parent
        source: "LockVideo.qml"
    }
    // Only that something arrived, not what it says. Hidden with Do Not Disturb.
    Rectangle {
        readonly property int count: Notifs.dnd ? 0 : Notifs.history.length
        x: 56
        y: 56
        visible: count > 0
        implicitWidth: pillRow.implicitWidth + 32
        implicitHeight: 48
        radius: height / 2
        color: Colors.surfaceContainer
        RowLayout {
            id: pillRow
            anchors.centerIn: parent
            spacing: 10
            Icon {
                text: "󰂚"
                font.pixelSize: Style.px(22)
                color: Colors.tertiary
            }
            StyledText {
                text: parent.parent.count
                font.pixelSize: Style.px(18)
            }
        }
    }

    // Designed on a 1400x820 grid, shrunk to fit smaller screens.
    Item {
        anchors.centerIn: parent
        width: 1400
        height: 820
        scale: Math.min(1, root.width / 1480, root.height / 900)

        // ---------- clock ----------
        Tile {
            width: 920
            height: 520
            color: Colors.primaryContainer

            StyledText {
                anchors.centerIn: parent
                text: `${root.time[0]}:${root.time[1]}`
                color: Colors.textOnPrimaryContainer
                font.pixelSize: Style.px(260)
                font.weight: Font.Bold
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 40
                text: root.time[2] ?? ""
                color: Colors.textOnPrimaryContainer
                font.pixelSize: Style.px(34)
            }
        }

        // ---------- date ----------
        Tile {
            x: 936
            width: 464
            height: Weather.ready ? 252 : 520
            color: Settings.dark ? Colors.tertiary : Colors.tertiaryContainer

            ColumnLayout {
                anchors.verticalCenter: parent.verticalCenter
                x: 40
                spacing: 0
                StyledText {
                    text: Qt.formatDate(clock.date, "dddd")
                    color: root.dateInk
                    font.pixelSize: Style.px(26)
                }
                StyledText {
                    text: Qt.formatDate(clock.date, "d MMM")
                    color: root.dateInk
                    font.pixelSize: Style.px(80)
                    font.weight: Font.Medium
                }
            }
        }

        // ---------- weather ----------
        Tile {
            x: 936
            y: 268
            width: 464
            height: 252
            visible: Weather.ready

            ColumnLayout {
                anchors.verticalCenter: parent.verticalCenter
                x: 40
                width: parent.width - 80
                spacing: 0
                Icon {
                    text: Weather.icon(Weather.code, root.hour < 6 || root.hour >= 18)
                    font.pixelSize: Style.px(52)
                    color: Colors.primary
                }
                StyledText {
                    text: `${Weather.temp}°`
                    font.pixelSize: Style.px(64)
                }
                StyledText {
                    Layout.fillWidth: true
                    text: `${Weather.desc}  ·  ↑ ${Weather.high}°  ↓ ${Weather.low}°`
                    color: Colors.textVariant
                    font.pixelSize: Style.px(18)
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    text: Weather.area
                    color: Colors.textVariant
                    font.pixelSize: Style.px(15)
                    elide: Text.ElideRight
                }
            }
        }

        // ---------- now playing ----------
        Tile {
            y: 536
            width: 600
            height: 284
            visible: Players.active !== null

            ColumnLayout {
                anchors.verticalCenter: parent.verticalCenter
                x: 40
                width: parent.width - 80
                spacing: 12

                RowLayout {
                    spacing: 20
                    ClippingRectangle {
                        implicitWidth: 88
                        implicitHeight: 88
                        radius: Style.shapeL
                        color: Colors.secondaryContainer
                        Image {
                            id: art
                            anchors.fill: parent
                            source: Players.active?.trackArtUrl ?? ""
                            sourceSize.width: 176
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                        Icon {
                            anchors.centerIn: parent
                            visible: art.status !== Image.Ready
                            text: "󰝚"
                            font.pixelSize: Style.px(40)
                            color: Colors.textOnSecondaryContainer
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        StyledText {
                            Layout.fillWidth: true
                            text: Players.active?.trackTitle || "Unknown title"
                            font.pixelSize: Style.px(26)
                            elide: Text.ElideRight
                        }
                        StyledText {
                            Layout.fillWidth: true
                            text: Players.active?.trackArtist ?? ""
                            visible: text !== ""
                            color: Colors.textVariant
                            font.pixelSize: Style.px(18)
                            elide: Text.ElideRight
                        }
                    }
                }
                SeekBar {
                    Layout.fillWidth: true
                    player: Players.active
                    fill: Colors.primary
                    dim: Colors.textVariant
                }
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 16
                    MediaButton {
                        icon: "󰒮"
                        label: "Previous track"
                        enabled: Players.active?.canGoPrevious ?? false
                        onClicked: Players.active.previous()
                    }
                    MediaButton {
                        implicitWidth: 128
                        icon: Players.active?.isPlaying ? "󰏤" : "󰐊"
                        label: "Play or pause"
                        active: true
                        onClicked: Players.active.togglePlaying()
                    }
                    MediaButton {
                        icon: "󰒭"
                        label: "Next track"
                        enabled: Players.active?.canGoNext ?? false
                        onClicked: Players.active.next()
                    }
                }
            }
        }

        // ---------- login and status ----------
        Tile {
            x: Players.active !== null ? 616 : 0
            y: 536
            width: 1400 - x
            height: 284

            RowLayout {
                x: 40
                y: 36
                spacing: 16
                ClippingRectangle {
                    implicitWidth: 72
                    implicitHeight: 56
                    radius: height / 2
                    color: Colors.primaryContainer
                    Image {
                        id: face
                        anchors.fill: parent
                        source: Profile.avatar
                        cache: false
                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: 144
                        visible: status === Image.Ready
                    }
                    Icon {
                        anchors.centerIn: parent
                        visible: face.status !== Image.Ready
                        text: "󰀄"
                        font.pixelSize: Style.px(28)
                        color: Colors.textOnPrimaryContainer
                    }
                }
                ColumnLayout {
                    spacing: 0
                    StyledText {
                        text: Profile.name
                        font.pixelSize: Style.px(28)
                    }
                    StyledText {
                        text: "Locked"
                        color: Colors.textVariant
                    }
                }
            }

            RowLayout {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 52
                spacing: 22

                StyledText {
                    readonly property var dev: Networking.devices.values.find(d => d.connected) ?? null
                    text: !dev ? "󰖪" : dev.type === DeviceType.Wired ? "󰈀" : "󰤨"
                    color: Colors.text
                    font.pixelSize: Style.px(18)
                }
                StyledText {
                    visible: Bluetooth.defaultAdapter?.enabled ?? false
                    text: Bluetooth.devices.values.some(d => d.connected) ? "󰂱" : "󰂯"
                    color: Colors.text
                    font.pixelSize: Style.px(18)
                }
                StyledText {
                    readonly property var bat: UPower.displayDevice
                    visible: bat?.isLaptopBattery ?? false
                    text: `${bat?.state === UPowerDeviceState.Charging ? "󰂄" : "󰁹"}  ${Math.round((bat?.percentage ?? 0) * 100)}%`
                    color: Colors.text
                    font.pixelSize: Style.px(16)
                }
            }

            // Password
            Rectangle {
                x: 40
                width: parent.width - 80
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 36
                height: 60
                radius: height / 2
                color: Colors.surfaceContainerLowest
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
                        font.family: Style.fontText
                        font.pixelSize: Style.px(18)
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
                            text: Lock.error !== "" ? `${Lock.error}${Lock.attempts > 0 ? `  ·  ${Lock.attempts} failed` : ""}` : Lock.busy ? "Checking…" : Lock.phoneWaiting ? "Approve on your phone…" : "Enter password"
                            color: Lock.error !== "" ? Colors.error : Colors.outline
                            font.pixelSize: Style.px(16)
                        }
                    }
                    Icon {
                        text: "󰈷"
                        color: Lock.phoneWaiting ? Colors.primary : fingerprintArea.containsMouse ? Colors.text : Colors.outline
                        Behavior on color { CAnim {} }
                        Accessible.role: Accessible.Button
                        Accessible.name: "Unlock with phone"

                        MouseArea {
                            id: fingerprintArea
                            anchors.fill: parent
                            anchors.margins: -8
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Lock.phoneUnlock()
                        }
                    }
                }
            }

            StyledText {
                x: 46
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 104
                visible: Lock.capsLock
                text: "󰘲  Caps Lock is on"
                color: Colors.tertiary
                font.pixelSize: Style.px(14)
            }
        }
    }
}
