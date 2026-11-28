import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.services
import qs.components

Card {
    id: root

    readonly property var player: Players.active

    function fmt(sec) {
        const s = Math.max(0, Math.floor(sec));
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
    }

    implicitWidth: 400

    // MPRIS doesn't push position updates; poll while visible.
    Timer {
        running: Visibility.dashboard && (root.player?.isPlaying ?? false)
        interval: 1000
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: root.player === null
        Item { Layout.fillHeight: true }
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
        Item { Layout.fillHeight: true }
    }

    ClippingRectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 120
        visible: root.player !== null
        radius: Style.radiusSmall
        color: Colors.surfaceContainerHigh

        Image {
            id: art
            anchors.fill: parent
            source: root.player?.trackArtUrl ?? ""
            sourceSize.width: 640
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        Icon {
            anchors.centerIn: parent
            visible: art.status !== Image.Ready
            text: "󰝚"
            font.pixelSize: 50
            color: Colors.textVariant
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        visible: root.player !== null
        spacing: 2
        StyledText {
            Layout.fillWidth: true
            text: root.player?.trackTitle || "Unknown title"
            font.pixelSize: 19
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        StyledText {
            Layout.fillWidth: true
            text: root.player?.trackArtist || root.player?.identity || ""
            color: Colors.textVariant
            elide: Text.ElideRight
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        visible: root.player !== null && (root.player?.lengthSupported ?? false)
        spacing: 4
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 4
            radius: 2
            color: Colors.surfaceContainerHighest
            Rectangle {
                height: parent.height
                radius: 2
                color: Colors.primary
                width: root.player?.length > 0 ? parent.width * Math.min(1, root.player.position / root.player.length) : 0
            }
        }
        RowLayout {
            Layout.fillWidth: true
            StyledText {
                text: root.fmt(root.player?.position ?? 0)
                font.pixelSize: 14
                color: Colors.textVariant
            }
            Item { Layout.fillWidth: true }
            StyledText {
                text: root.fmt(root.player?.length ?? 0)
                font.pixelSize: 14
                color: Colors.textVariant
            }
        }
    }

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        visible: root.player !== null
        spacing: 12
        IconButton {
            icon: "󰒮"
            label: "Previous track"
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
            enabled: root.player?.canGoNext ?? false
            onClicked: root.player.next()
        }
    }
}
