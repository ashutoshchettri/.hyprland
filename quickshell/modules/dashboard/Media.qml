import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.services
import qs.components

// The dashboard's Media tab: the cover fills the panel, fading into the surface
// under the player picker, track, seek bar and controls.
ColumnLayout {
    id: root

    readonly property var player: Players.active

    spacing: 8

    ClippingRectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: 420
        radius: Math.round(28 * Settings.radiusScale)
        color: Colors.primaryContainer
        Icon {
            anchors.centerIn: parent
            text: "music_note"
            font.pixelSize: Style.px(96)
            color: Colors.textOnPrimaryContainer
        }
        Image {
            anchors.fill: parent
            source: root.player?.trackArtUrl ?? ""
            sourceSize.width: 1200
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.25; color: Colors.alpha(Colors.surface, 0) }
                GradientStop { position: 0.75; color: Colors.alpha(Colors.surface, 0.93) }
            }
        }

        ColumnLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 24
            spacing: 8

            // One chip per player, when there is a choice.
            Row {
                visible: Players.all.length > 1
                spacing: 8
                Repeater {
                    model: Players.all
                    delegate: PillButton {
                        required property var modelData
                        text: modelData.identity
                        filled: root.player === modelData
                        onClicked: Players.picked = modelData
                    }
                }
            }
            StyledText {
                visible: Players.all.length === 1
                text: root.player?.identity ?? ""
                font.pixelSize: Style.textLabel
                color: Colors.textVariant
            }

            StyledText {
                Layout.fillWidth: true
                text: root.player ? root.player.trackTitle || "Unknown title" : "Nothing playing"
                textFormat: Text.PlainText
                font.pixelSize: Style.textHeadline
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                visible: text !== ""
                text: [root.player?.trackArtist, root.player?.trackAlbum].filter(s => s).join(" · ")
                textFormat: Text.PlainText
                color: Colors.textVariant
                elide: Text.ElideRight
            }

            SeekBar {
                Layout.fillWidth: true
                visible: root.player?.lengthSupported ?? false
                player: root.player
                fill: Colors.primary
                dim: Colors.textVariant
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                visible: root.player !== null
                spacing: 8
                PillButton {
                    icon: "shuffle"
                    label: "Shuffle"
                    visible: root.player?.shuffleSupported ?? false
                    filled: root.player?.shuffle ?? false
                    onClicked: root.player.shuffle = !root.player.shuffle
                }
                PillButton {
                    icon: "skip_previous"
                    label: "Previous track"
                    implicitHeight: 56
                    enabled: root.player?.canGoPrevious ?? false
                    onClicked: root.player.previous()
                }
                // Pill when paused, rounded square while playing.
                PillButton {
                    icon: root.player?.isPlaying ? "pause" : "play_arrow"
                    label: "Play or pause"
                    implicitWidth: 120
                    implicitHeight: 64
                    radius: root.player?.isPlaying ? Math.round(20 * Settings.radiusScale) : height / 2
                    filled: true
                    onClicked: root.player.togglePlaying()
                    Behavior on radius { Anim { duration: Style.anim } }
                }
                PillButton {
                    icon: "skip_next"
                    label: "Next track"
                    implicitHeight: 56
                    enabled: root.player?.canGoNext ?? false
                    onClicked: root.player.next()
                }
                PillButton {
                    icon: root.player?.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"
                    label: "Repeat"
                    visible: root.player?.loopSupported ?? false
                    filled: (root.player?.loopState ?? MprisLoopState.None) !== MprisLoopState.None
                    // Off, whole playlist, one track.
                    onClicked: root.player.loopState = root.player.loopState === MprisLoopState.None ? MprisLoopState.Playlist
                        : root.player.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None
                }
            }
        }
    }
}
