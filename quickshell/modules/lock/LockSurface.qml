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

// One lock screen per monitor. The blurred wallpaper (live if it is a video)
// stays in view: clock, date and weather sit straight on it at the top, login
// at the bottom center, now playing and status in the bottom corners.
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
    // Text straight on the wallpaper: it is dimmed in both themes, so always light.
    readonly property color ink: "white"

    // Background: wallpaper, blurred and dimmed; the blur is light enough to see a video move.
    // The blur is this item's own layer: a hidden source for MultiEffect would freeze the video.
    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect {
            blurEnabled: true
            blur: 1.0
            blurMax: 32
            brightness: -0.25
            autoPaddingEnabled: false
        }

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
    }

    // ---------- clock, date, weather ----------
    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.1
        spacing: 0

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDate(clock.date, "dddd, d MMMM")
            color: root.ink
            font.pixelSize: Style.px(26)
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: `${root.time[0]}:${root.time[1]}`
            color: root.ink
            font.pixelSize: Style.px(150)
            font.weight: Font.Bold
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            visible: Weather.ready
            spacing: 10
            Icon {
                text: Weather.icon(Weather.code, root.hour < 6 || root.hour >= 18)
                font.pixelSize: Style.px(24)
                color: root.ink
            }
            StyledText {
                text: `${Weather.temp}°  ${Weather.desc}`
                color: root.ink
                font.pixelSize: Style.px(18)
            }
        }
    }

    // ---------- login ----------
    ColumnLayout {
        id: login
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 56
        spacing: 12

        ClippingRectangle {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 72
            implicitHeight: 72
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
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Profile.name
            color: root.ink
            font.pixelSize: Style.px(20)
        }
        // Password
        Rectangle {
            Layout.preferredWidth: 400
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
    // Below the field, so it does not move the login when it appears.
    StyledText {
        anchors.top: login.bottom
        anchors.topMargin: 12
        anchors.horizontalCenter: parent.horizontalCenter
        visible: Lock.capsLock
        text: "󰘲  Caps Lock is on"
        color: root.ink
        font.pixelSize: Style.px(14)
    }

    // ---------- now playing ----------
    Rectangle {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 56
        // Never under the login on a narrow screen.
        width: Math.min(360, (root.width - login.width) / 2 - 80)
        height: media.implicitHeight + 40
        radius: Style.shapeL
        color: Colors.alpha(Colors.surfaceContainer, 0.7)
        visible: Players.active !== null

        ColumnLayout {
            id: media
            anchors.centerIn: parent
            width: parent.width - 40
            spacing: 12

            RowLayout {
                spacing: 16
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
                    Layout.fillWidth: true
                    spacing: 2
                    StyledText {
                        Layout.fillWidth: true
                        text: Players.active?.trackTitle || "Unknown title"
                        font.pixelSize: Style.px(18)
                        elide: Text.ElideRight
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: Players.active?.trackArtist ?? ""
                        visible: text !== ""
                        color: Colors.textVariant
                        font.pixelSize: Style.px(14)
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
                    size: 44
                    implicitWidth: 60
                    icon: "󰒮"
                    label: "Previous track"
                    enabled: Players.active?.canGoPrevious ?? false
                    onClicked: Players.active.previous()
                }
                MediaButton {
                    size: 44
                    implicitWidth: 88
                    icon: Players.active?.isPlaying ? "󰏤" : "󰐊"
                    label: "Play or pause"
                    active: true
                    onClicked: Players.active.togglePlaying()
                }
                MediaButton {
                    size: 44
                    implicitWidth: 60
                    icon: "󰒭"
                    label: "Next track"
                    enabled: Players.active?.canGoNext ?? false
                    onClicked: Players.active.next()
                }
            }
        }
    }

    // ---------- status ----------
    RowLayout {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 56
        spacing: 22

        // Only that something arrived, not what it says. Hidden with Do Not Disturb.
        StyledText {
            readonly property int count: Notifs.dnd ? 0 : Notifs.history.length
            visible: count > 0
            text: `󰂚  ${count}`
            color: root.ink
            font.pixelSize: Style.px(16)
        }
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
}
