import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Widgets
import qs.services
import qs.components

// Now playing: the album art fills the whole card, blurred and darkened so the
// title, progress and controls on top stay readable.
ClippingRectangle {
    id: root

    readonly property var player: Players.active
    readonly property bool hasArt: art.status === Image.Ready

    function fmt(sec) {
        const s = Math.max(0, Math.floor(sec));
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
    }

    implicitWidth: 400
    implicitHeight: content.implicitHeight + Style.padding * 2
    radius: Style.radius
    color: Colors.alpha(Colors.surfaceContainer, Style.cardAlpha)

    // MPRIS doesn't push position updates; poll while visible.
    Timer {
        running: (Visibility.dashboard || Lock.locked) && (root.player?.isPlaying ?? false)
        interval: 1000
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    // Background: blurred art + gradient for contrast.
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
        visible: root.player !== null && root.hasArt
        source: art
        blurEnabled: true
        blur: 1.0
        blurMax: 48
        saturation: 0.15
        autoPaddingEnabled: false
    }
    Rectangle {
        anchors.fill: parent
        visible: root.player !== null && root.hasArt
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.2) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.6) }
        }
    }

    // Nothing playing
    ColumnLayout {
        anchors.centerIn: parent
        visible: root.player === null
        Icon {
            Layout.alignment: Qt.AlignHCenter
            text: "󰝛"
            font.pixelSize: 45
            color: Colors.outline
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: "Nothing playing"
            color: Colors.textVariant
        }
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: Style.padding
        visible: root.player !== null
        spacing: 10

        // App that is playing
        StyledText {
            text: `󰝚  ${root.player?.identity ?? ""}`
            font.pixelSize: 13
            color: Qt.rgba(1, 1, 1, 0.7)
        }
        Item { Layout.fillHeight: true }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            StyledText {
                Layout.fillWidth: true
                text: root.player?.trackTitle || "Unknown title"
                font.pixelSize: 22
                font.weight: Font.Bold
                color: "white"
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                text: root.player?.trackArtist || ""
                visible: text !== ""
                color: Qt.rgba(1, 1, 1, 0.8)
                elide: Text.ElideRight
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: root.player?.lengthSupported ?? false
            spacing: 4
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 4
                radius: 2
                color: Qt.rgba(1, 1, 1, 0.25)
                Rectangle {
                    height: parent.height
                    radius: 2
                    color: "white"
                    width: root.player?.length > 0 ? parent.width * Math.min(1, root.player.position / root.player.length) : 0
                }
            }
            RowLayout {
                Layout.fillWidth: true
                StyledText {
                    text: root.fmt(root.player?.position ?? 0)
                    font.pixelSize: 13
                    color: Qt.rgba(1, 1, 1, 0.7)
                }
                Item { Layout.fillWidth: true }
                StyledText {
                    text: root.fmt(root.player?.length ?? 0)
                    font.pixelSize: 13
                    color: Qt.rgba(1, 1, 1, 0.7)
                }
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 18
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
                size: 55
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
