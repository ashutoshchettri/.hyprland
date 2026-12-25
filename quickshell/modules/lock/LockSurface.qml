import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.UPower
import qs.services
import qs.components

// One lock screen per monitor. The wallpaper (live if it is a video) stays sharp and
// in view: clock and login sit in the bottom left corner, now playing bottom right,
// notifications top left, status top right. Shading at the edges keeps the text readable.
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
    // Text straight on the wallpaper, which is shaded in both themes, so always light.
    readonly property color ink: "white"
    readonly property int margin: 72

    // ---------- wallpaper ----------
    Image {
        anchors.fill: parent
        source: `file://${Quickshell.env("HOME")}/.cache/hypr/current_wallpaper`
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    // Loaded by URL: if QtMultimedia is missing, only the video is lost, not the lock screen.
    Loader {
        anchors.fill: parent
        source: "LockVideo.qml"
    }
    Rectangle {
        width: Math.min(1100, parent.width)
        height: parent.height
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.rgba(0, 0, 0, 0.72) }
            GradientStop { position: 0.4; color: Qt.rgba(0, 0, 0, 0.42) }
            GradientStop { position: 1; color: "transparent" }
        }
    }
    Rectangle {
        width: parent.width
        height: 160
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(0, 0, 0, 0.5) }
            GradientStop { position: 1; color: "transparent" }
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 240
        gradient: Gradient {
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.7) }
        }
    }

    // ---------- notifications ----------
    // Only that something arrived, not what it says. Hidden with Do Not Disturb.
    StyledText {
        readonly property int count: Notifs.dnd ? 0 : Notifs.history.length
        x: root.margin
        y: 48
        visible: count > 0
        text: `󰂚  ${count}`
        color: root.ink
        font.pixelSize: Style.px(18)
    }

    // ---------- status ----------
    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: root.margin
        y: 48
        spacing: 24

        StyledText {
            readonly property var dev: Networking.devices.values.find(d => d.connected) ?? null
            text: !dev ? "󰖪" : dev.type === DeviceType.Wired ? "󰈀" : "󰤨"
            color: root.ink
            font.pixelSize: Style.px(18)
        }
        StyledText {
            visible: Bluetooth.defaultAdapter?.enabled ?? false
            text: Bluetooth.devices.values.some(d => d.connected) ? "󰂱" : "󰂯"
            color: root.ink
            font.pixelSize: Style.px(18)
        }
        StyledText {
            readonly property var bat: UPower.displayDevice
            visible: bat?.isLaptopBattery ?? false
            text: `${bat?.state === UPowerDeviceState.Charging ? "󰂄" : "󰁹"}  ${Math.round((bat?.percentage ?? 0) * 100)}%`
            color: root.ink
            font.pixelSize: Style.px(16)
        }
    }

    // The clock as drawn, without the space around its digits: the login below lines up with it.
    TextMetrics {
        id: timeInk
        font: time.font
        text: time.text
    }

    // ---------- weather, clock, date, login ----------
    ColumnLayout {
        id: login
        x: root.margin
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.margin
        spacing: 0

        RowLayout {
            visible: Weather.ready
            spacing: 10
            Icon {
                text: Weather.icon(Weather.code, root.hour < 6 || root.hour >= 18)
                font.pixelSize: Style.px(22)
                color: root.ink
            }
            StyledText {
                text: `${Weather.temp}°  ${Weather.desc}`
                color: root.ink
                font.pixelSize: Style.px(18)
            }
        }
        StyledText {
            id: time
            Layout.leftMargin: -timeInk.tightBoundingRect.x // drop the first digit's own side space
            text: `${root.time[0]}:${root.time[1]}`
            color: root.ink
            font.pixelSize: Style.px(168)
            font.weight: Font.Bold
            font.features: ({ tnum: 1 }) // equal digits: the width barely changes with the time
        }
        StyledText {
            text: Qt.formatDate(clock.date, "dddd, d MMMM")
            color: root.ink
            font.pixelSize: Style.px(26)
        }
        RowLayout {
            Layout.topMargin: 40
            spacing: 16

            ClippingRectangle {
                implicitWidth: 56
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
            // Password
            Rectangle {
                Layout.preferredWidth: timeInk.tightBoundingRect.width - 72 // ends where the clock does
                implicitHeight: 56
                radius: height / 2
                color: Colors.alpha(Colors.surfaceContainerLowest, 0.8)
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
        }
    }
    // Below the field, so it does not move the login when it appears.
    StyledText {
        anchors.top: login.bottom
        anchors.topMargin: 12
        x: root.margin + 72 // in line with the field
        visible: Lock.capsLock
        text: "󰘲  Caps Lock is on"
        color: root.ink
        font.pixelSize: Style.px(14)
    }

    // ---------- now playing ----------
    RowLayout {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.margin
        spacing: 16
        visible: Players.active !== null

        ClippingRectangle {
            implicitWidth: 56
            implicitHeight: 56
            radius: Style.shapeM
            color: Colors.secondaryContainer
            Image {
                id: art
                anchors.fill: parent
                source: Players.active?.trackArtUrl ?? ""
                sourceSize.width: 112
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            Icon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                text: "󰝚"
                font.pixelSize: Style.px(26)
                color: Colors.textOnSecondaryContainer
            }
        }
        ColumnLayout {
            Layout.preferredWidth: 220
            spacing: 2
            StyledText {
                Layout.fillWidth: true
                text: Players.active?.trackTitle || "Unknown title"
                color: root.ink
                font.pixelSize: Style.px(18)
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                text: Players.active?.trackArtist ?? ""
                visible: text !== ""
                color: root.ink
                opacity: 0.8
                font.pixelSize: Style.px(14)
                elide: Text.ElideRight
            }
        }
        IconButton {
            size: 44
            icon: "󰒮"
            label: "Previous track"
            fg: root.ink
            enabled: Players.active?.canGoPrevious ?? false
            opacity: enabled ? 1 : 0.4
            onClicked: Players.active.previous()
        }
        IconButton {
            size: 48
            icon: Players.active?.isPlaying ? "󰏤" : "󰐊"
            label: "Play or pause"
            active: true
            onClicked: Players.active.togglePlaying()
        }
        IconButton {
            size: 44
            icon: "󰒭"
            label: "Next track"
            fg: root.ink
            enabled: Players.active?.canGoNext ?? false
            opacity: enabled ? 1 : 0.4
            onClicked: Players.active.next()
        }
    }
}
