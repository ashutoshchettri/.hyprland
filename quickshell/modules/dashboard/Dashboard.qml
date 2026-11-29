import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.components

// Opened from the island. While something plays, the blurred album art fills
// the whole panel: clock top-left, profile and weather pills top-right, the
// track with seek bar and controls along the bottom, and the visualizer behind
// it. With nothing playing the media part doesn't exist: the panel shrinks to
// the clock and the pills.
DropPanel {
    id: root

    readonly property var player: Players.active
    readonly property bool media: player !== null
    // White over the art, theme text over the plain panel.
    readonly property color ink: media ? "white" : Colors.text
    readonly property color inkDim: media ? Qt.rgba(1, 1, 1, 0.78) : Colors.textVariant
    readonly property color pillColor: media ? Qt.rgba(0.06, 0.08, 0.06, 0.55) : Colors.alpha(Colors.surfaceContainer, Style.cardAlpha)

    padding: 0
    onOpenChanged: if (open)
        Weather.refresh()

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ClippingRectangle {
        id: body
        implicitWidth: 760
        implicitHeight: root.media ? 460 : top.implicitHeight + 56
        radius: Style.radius
        color: "transparent"

        // ---------- background: blurred art, shade, visualizer ----------
        Image {
            id: art
            anchors.fill: parent
            visible: false // drawn through the blur below
            source: root.player?.trackArtUrl ?? ""
            sourceSize.width: 400
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        MultiEffect {
            anchors.fill: parent
            visible: root.media && art.status === Image.Ready
            source: art
            blurEnabled: true
            blur: 1.0
            blurMax: 64
            saturation: 0.2
            autoPaddingEnabled: false
        }
        Rectangle {
            anchors.fill: parent
            visible: root.media
            color: art.status === Image.Ready ? Qt.rgba(0, 0, 0, 0.4) : Colors.alpha(Colors.primaryContainer, 0.6)
        }
        Row {
            id: spectrum
            readonly property int stick: 5
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 150
            visible: root.media && Cava.values.length > 0
            spacing: Cava.values.length > 1 ? (width - Cava.values.length * stick) / (Cava.values.length - 1) : 0
            Repeater {
                model: Cava.values.length
                delegate: Rectangle {
                    required property int index
                    width: spectrum.stick
                    height: Math.max(2, spectrum.height * (Cava.values[index] ?? 0) / 100)
                    anchors.bottom: parent.bottom
                    radius: width / 2
                    color: Qt.rgba(1, 1, 1, 0.14)
                }
            }
        }

        // ---------- top: clock, profile and weather ----------
        RowLayout {
            id: top
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 28

            ColumnLayout {
                spacing: 0
                StyledText {
                    readonly property int hour: clock.date.getHours()
                    visible: !root.media
                    text: `${hour < 5 ? "Good night" : hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening"}, ${Profile.name}`
                    color: root.inkDim
                    font.pixelSize: 15
                }
                StyledText {
                    // "hh" is only 12-hour when AP is in the same format string.
                    readonly property var parts: Qt.formatDateTime(clock.date, "hh mm AP").split(" ")
                    text: `${parts[0]}:<font color="${Colors.primary}">${parts[1]}</font>`
                    textFormat: Text.StyledText
                    color: root.ink
                    font.pixelSize: root.media ? 88 : 110
                    font.weight: Font.ExtraBold
                    font.letterSpacing: -4
                }
                StyledText {
                    Layout.topMargin: -6
                    text: `${Qt.formatDateTime(clock.date, "AP")}  ·  ${Qt.formatDate(clock.date, "dddd, d MMMM")}`
                    color: root.inkDim
                    font.pixelSize: 16
                }
            }

            Item { Layout.fillWidth: true }

            ColumnLayout {
                Layout.alignment: Qt.AlignTop
                spacing: 10

                Pill {
                    id: profilePill
                    Layout.alignment: Qt.AlignRight
                    color: root.pillColor
                    Accessible.role: Accessible.Button
                    Accessible.name: "Change profile picture"
                    ClippingRectangle {
                        implicitWidth: 30
                        implicitHeight: 30
                        radius: 15
                        color: Colors.primaryContainer
                        border.width: 2
                        border.color: Colors.primary
                        Image {
                            id: face
                            anchors.fill: parent
                            source: Profile.avatar
                            cache: false
                            asynchronous: true
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 64
                            visible: status === Image.Ready
                        }
                        Icon {
                            anchors.centerIn: parent
                            visible: face.status !== Image.Ready
                            text: "󰀄"
                            font.pixelSize: 16
                            color: Colors.textOnPrimaryContainer
                        }
                    }
                    StyledText {
                        text: Profile.name
                        color: root.ink
                        font.weight: Font.Bold
                    }
                }
                MouseArea {
                    // Click the profile pill to pick a new picture.
                    parent: profilePill
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Visibility.toggleLauncher("avatar")
                }

                Pill {
                    Layout.alignment: Qt.AlignRight
                    color: root.pillColor
                    visible: Weather.ready
                    Icon {
                        readonly property int hour: clock.date.getHours()
                        text: Weather.icon(Weather.code, hour < 6 || hour >= 18)
                        color: Colors.primary
                    }
                    StyledText {
                        text: `${Weather.temp}°  ${Weather.desc}`
                        color: root.ink
                    }
                }
                StyledText {
                    Layout.alignment: Qt.AlignRight
                    Layout.rightMargin: 8
                    visible: Weather.ready
                    text: `↑ ${Weather.high}°  ↓ ${Weather.low}°`
                    color: root.inkDim
                    font.pixelSize: 13
                }
            }
        }

        // ---------- bottom: now playing ----------
        RowLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 28
            visible: root.media
            spacing: 22

            ClippingRectangle {
                Layout.alignment: Qt.AlignBottom
                implicitWidth: 140
                implicitHeight: 140
                radius: Style.radiusSmall
                color: Qt.rgba(0, 0, 0, 0.3)
                Image {
                    anchors.fill: parent
                    source: art.source
                    sourceSize.width: 280
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                Icon {
                    anchors.centerIn: parent
                    visible: art.status !== Image.Ready
                    text: "󰝚"
                    font.pixelSize: 44
                    color: Qt.rgba(1, 1, 1, 0.6)
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignBottom
                spacing: 2

                StyledText {
                    text: `NOW PLAYING  ·  ${root.player?.identity ?? ""}`
                    color: Qt.rgba(1, 1, 1, 0.7)
                    font.pixelSize: 12
                }
                StyledText {
                    Layout.fillWidth: true
                    text: root.player?.trackTitle || "Unknown title"
                    color: "white"
                    font.pixelSize: 24
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    text: root.player?.trackArtist ?? ""
                    visible: text !== ""
                    color: Qt.rgba(1, 1, 1, 0.82)
                    elide: Text.ElideRight
                }
                SeekBar {
                    Layout.fillWidth: true
                    Layout.topMargin: 10
                    player: root.player
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: 20
                spacing: 10
                IconButton {
                    icon: "󰒮"
                    label: "Previous track"
                    fg: "white"
                    enabled: root.player?.canGoPrevious ?? false
                    onClicked: root.player.previous()
                }
                IconButton {
                    icon: root.player?.isPlaying ? "󰏤" : "󰐊"
                    label: "Play or pause"
                    size: 58
                    active: true
                    onClicked: root.player.togglePlaying()
                }
                IconButton {
                    icon: "󰒭"
                    label: "Next track"
                    fg: "white"
                    enabled: root.player?.canGoNext ?? false
                    onClicked: root.player.next()
                }
            }
        }
    }
}
