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

// One lock screen per monitor, no cards, using the corners: weather top-left,
// status top-right, a large clock with greeting and date in the center, now
// playing bottom-left, avatar, name and password bottom-right.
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

    function fmt(sec) {
        const s = Math.max(0, Math.floor(sec));
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
    }
    // MPRIS doesn't push position updates; poll while playing.
    Timer {
        running: Players.active?.isPlaying ?? false
        interval: 1000
        repeat: true
        onTriggered: Players.active.positionChanged()
    }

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
    // Shade the top and bottom edges so corner text reads on bright wallpapers
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.3) }
            GradientStop { position: 0.3; color: Qt.rgba(0, 0, 0, 0.0) }
            GradientStop { position: 0.7; color: Qt.rgba(0, 0, 0, 0.0) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.35) }
        }
    }

    // Spectrum along the bottom edge while music plays (follows the
    // control-center visualizer toggle, like the bar's island).
    Row {
        id: spectrum
        readonly property int stick: 6
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 180
        visible: Cava.values.length > 0
        spacing: Cava.values.length > 1 ? (width - Cava.values.length * stick) / (Cava.values.length - 1) : 0
        Repeater {
            model: Cava.values.length
            delegate: Rectangle {
                required property int index
                width: spectrum.stick
                height: Math.max(3, spectrum.height * (Cava.values[index] ?? 0) / 100)
                anchors.bottom: parent.bottom
                radius: width / 2
                color: Colors.alpha(Colors.primary, 0.18)
            }
        }
    }

    // ---------- top-left: weather ----------
    RowLayout {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 56
        spacing: 18
        visible: Weather.ready

        Icon {
            text: Weather.icon(Weather.code, root.hour < 6 || root.hour >= 18)
            font.pixelSize: 64
            color: Colors.primary
        }
        ColumnLayout {
            spacing: 0
            StyledText {
                text: `${Weather.temp}°  ${Weather.desc}`
                font.pixelSize: 28
                font.weight: Font.DemiBold
            }
            StyledText {
                text: `󰍎 ${Weather.area}  ·  ↑ ${Weather.high}°  ↓ ${Weather.low}°`
                color: Colors.textVariant
                font.pixelSize: 15
            }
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

    // ---------- center: clock ----------
    ColumnLayout {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -60
        spacing: 0

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: `${root.hour < 5 ? "Good night" : root.hour < 12 ? "Good morning" : root.hour < 18 ? "Good afternoon" : "Good evening"}, ${Profile.name}`
            color: Colors.textVariant
            font.pixelSize: 22
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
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
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: -12
            text: Qt.formatDate(clock.date, "dddd, d MMMM yyyy")
            font.pixelSize: 26
            color: Colors.text
        }
    }

    // ---------- bottom-left: now playing ----------
    RowLayout {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 56
        width: 460
        spacing: 18
        visible: Players.active !== null

        ClippingRectangle {
            implicitWidth: 84
            implicitHeight: 84
            radius: Style.radiusSmall
            color: Colors.alpha(Colors.surfaceContainer, 0.6)
            Image {
                id: art
                anchors.fill: parent
                source: Players.active?.trackArtUrl ?? ""
                sourceSize.width: 168
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            Icon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                text: "󰝚"
                font.pixelSize: 34
                color: Colors.outline
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            StyledText {
                Layout.fillWidth: true
                text: Players.active?.trackTitle || "Unknown title"
                font.pixelSize: 20
                font.weight: Font.Bold
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                text: Players.active?.trackArtist ?? ""
                visible: text !== ""
                color: Colors.textVariant
                elide: Text.ElideRight
            }
            // Progress with elapsed / total time
            ColumnLayout {
                Layout.fillWidth: true
                Layout.topMargin: 8
                visible: Players.active?.lengthSupported ?? false
                spacing: 4
                Rectangle {
                    id: track
                    readonly property real frac: seek.pressed ? Math.max(0, Math.min(1, (seek.mouseX + seek.anchors.margins) / width)) : Players.active?.length > 0 ? Math.min(1, Players.active.position / Players.active.length) : 0
                    Layout.fillWidth: true
                    implicitHeight: seek.containsMouse || seek.pressed ? 6 : 4
                    radius: height / 2
                    color: Colors.alpha(Colors.text, 0.2)
                    Rectangle {
                        height: parent.height
                        radius: height / 2
                        color: Colors.primary
                        width: parent.width * track.frac
                    }
                    // Click or drag to seek; the jump happens on release.
                    MouseArea {
                        id: seek
                        anchors.fill: parent
                        anchors.margins: -8 // easier to hit than the 4 px bar
                        enabled: Players.active?.canSeek ?? false
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onReleased: Players.active.position = track.frac * Players.active.length
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    StyledText {
                        text: root.fmt(seek.pressed ? track.frac * Players.active.length : Players.active?.position ?? 0)
                        color: Colors.textVariant
                        font.pixelSize: 13
                    }
                    Item { Layout.fillWidth: true }
                    StyledText {
                        text: root.fmt(Players.active?.length ?? 0)
                        color: Colors.textVariant
                        font.pixelSize: 13
                    }
                }
            }
            RowLayout {
                Layout.topMargin: 2
                spacing: 10
                IconButton {
                    icon: "󰒮"
                    label: "Previous track"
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
                    enabled: Players.active?.canGoNext ?? false
                    onClicked: Players.active.next()
                }
            }
        }
    }

    // ---------- bottom-right: user and password ----------
    ColumnLayout {
        id: login
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 56
        width: 380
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
