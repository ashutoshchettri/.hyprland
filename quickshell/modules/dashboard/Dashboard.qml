import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.components

// Opened from the island.
// Top left: greeting, a large clock, the date and a weather card.
// Top right: the month calendar.
// Bottom, only while a player exists: an edge-to-edge strip with the blurred
// album art, the visualizer, the track, seek bar and controls. With nothing
// playing the strip doesn't exist and the panel ends after the calendar.
DropPanel {
    id: root

    readonly property var player: Players.active
    readonly property bool media: player !== null

    padding: 0
    onOpenChanged: if (open) {
        Weather.refresh();
        calendar.reset();
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ClippingRectangle {
        implicitWidth: 900
        implicitHeight: top.implicitHeight + 56 + (root.media ? strip.height : 0)
        radius: Style.radius
        color: "transparent"

        RowLayout {
            id: top
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 28
            spacing: 28

            // ---------- clock, date, weather ----------
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                StyledText {
                    readonly property int hour: clock.date.getHours()
                    text: hour < 5 ? "Good night" : hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening"
                    color: Colors.textVariant
                    font.pixelSize: 16
                }
                RowLayout {
                    spacing: 10
                    StyledText {
                        // "hh" is only 12-hour when AP is in the same format string.
                        readonly property var parts: Qt.formatDateTime(clock.date, "hh mm AP").split(" ")
                        text: `${parts[0]}:<font color="${Colors.primary}">${parts[1]}</font>`
                        textFormat: Text.StyledText
                        font.pixelSize: 104
                        font.weight: Font.ExtraBold
                        font.letterSpacing: -5
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignBottom
                        Layout.bottomMargin: 22
                        text: Qt.formatDateTime(clock.date, "AP")
                        color: Colors.primary
                        font.pixelSize: 22
                        font.weight: Font.Bold
                    }
                }
                StyledText {
                    Layout.topMargin: -8
                    text: Qt.formatDate(clock.date, "dddd, d MMMM yyyy")
                    font.pixelSize: 18
                }

                Item { Layout.fillHeight: true; Layout.minimumHeight: 20 }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 96
                    radius: Style.radiusSmall + 5
                    color: Colors.alpha(Colors.surfaceContainer, Style.cardAlpha)

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
                        spacing: 16
                        visible: Weather.ready

                        Icon {
                            readonly property int hour: clock.date.getHours()
                            text: Weather.icon(Weather.code, hour < 6 || hour >= 18)
                            color: Colors.primary
                            font.pixelSize: 44
                        }
                        ColumnLayout {
                            spacing: 0
                            StyledText {
                                text: `${Weather.temp}°`
                                font.pixelSize: 32
                                font.weight: Font.Bold
                            }
                            StyledText {
                                text: Weather.desc
                                color: Colors.textVariant
                                font.pixelSize: 14
                            }
                        }
                        Item { Layout.fillWidth: true }
                        ColumnLayout {
                            spacing: 4
                            StyledText {
                                Layout.alignment: Qt.AlignRight
                                text: `↑ ${Weather.high}°  ↓ ${Weather.low}°`
                                font.pixelSize: 14
                            }
                            StyledText {
                                Layout.alignment: Qt.AlignRight
                                text: `󰖎 ${Weather.humidity}%  󰖝 ${Weather.wind} km/h`
                                color: Colors.textVariant
                                font.pixelSize: 13
                            }
                        }
                    }
                    StyledText {
                        anchors.centerIn: parent
                        visible: !Weather.ready
                        text: Weather.failed ? "Weather unavailable" : "Loading weather…"
                        color: Colors.textVariant
                    }
                }
            }

            Rectangle {
                Layout.fillHeight: true
                implicitWidth: 1
                color: Colors.alpha(Colors.outline, 0.25)
            }

            // ---------- calendar ----------
            MonthCalendar {
                id: calendar
                Layout.preferredWidth: 330
                Layout.alignment: Qt.AlignTop
            }
        }

        // ---------- now playing strip ----------
        Item {
            id: strip
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 176
            visible: root.media

            Image {
                id: art
                anchors.fill: parent
                visible: false // drawn through the blur below
                source: root.player?.trackArtUrl ?? ""
                sourceSize.width: 500
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            MultiEffect {
                anchors.fill: parent
                visible: art.status === Image.Ready
                source: art
                blurEnabled: true
                blur: 1.0
                blurMax: 64
                saturation: 0.2
                autoPaddingEnabled: false
            }
            Rectangle {
                anchors.fill: parent
                color: art.status === Image.Ready ? Qt.rgba(0, 0, 0, 0.45) : Colors.alpha(Colors.primaryContainer, 0.7)
            }
            Row {
                id: spectrum
                readonly property int stick: 5
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: parent.height * 0.8
                visible: Cava.values.length > 0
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

            RowLayout {
                anchors.fill: parent
                anchors.margins: 22
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                spacing: 22

                ClippingRectangle {
                    implicitWidth: 132
                    implicitHeight: 132
                    radius: Style.radiusSmall
                    color: Qt.rgba(0, 0, 0, 0.3)
                    Image {
                        anchors.fill: parent
                        source: art.source
                        sourceSize.width: 264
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
                        font.pixelSize: 22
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
                        Layout.topMargin: 8
                        player: root.player
                    }
                }

                RowLayout {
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
}
