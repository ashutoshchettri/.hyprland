import QtQuick
import QtQuick.Layouts
import qs.services

// Track progress with elapsed / total time. Click or drag to seek; the
// seek is applied on release so dragging doesn't stutter the player.
ColumnLayout {
    id: root

    required property var player
    property color fill: "white"
    property color dim: Qt.rgba(1, 1, 1, 0.7)

    function fmt(sec) {
        const s = Math.max(0, Math.floor(sec));
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
    }

    visible: player?.lengthSupported ?? false
    spacing: 4

    // MPRIS doesn't push position updates; poll while playing.
    Timer {
        running: root.visible && (root.player?.isPlaying ?? false)
        interval: 1000
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    Rectangle {
        id: track
        readonly property real frac: seek.pressed ? Math.max(0, Math.min(1, (seek.mouseX + seek.anchors.margins) / width)) : root.player?.length > 0 ? Math.min(1, root.player.position / root.player.length) : 0
        Layout.fillWidth: true
        implicitHeight: seek.containsMouse || seek.pressed ? 6 : 4
        radius: height / 2
        color: Qt.alpha(root.dim, 0.3)
        Rectangle {
            height: parent.height
            radius: height / 2
            color: root.fill
            width: parent.width * track.frac
        }
        MouseArea {
            id: seek
            anchors.fill: parent
            anchors.margins: -8 // easier to hit than the 4 px bar
            enabled: root.player?.canSeek ?? false
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onReleased: root.player.position = track.frac * root.player.length
        }
    }
    RowLayout {
        Layout.fillWidth: true
        StyledText {
            text: root.fmt(seek.pressed ? track.frac * root.player.length : root.player?.position ?? 0)
            color: root.dim
            font.pixelSize: Style.px(13)
        }
        Item { Layout.fillWidth: true }
        StyledText {
            text: root.fmt(root.player?.length ?? 0)
            color: root.dim
            font.pixelSize: Style.px(13)
        }
    }
}
