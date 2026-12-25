import QtQuick
import QtMultimedia
import Quickshell

// The live wallpaper, silent. Invisible until it plays, so without a video the
// still wallpaper behind it shows.
Item {
    MediaPlayer {
        id: player
        source: `file://${Quickshell.env("HOME")}/.cache/hypr/current_video`
        videoOutput: output
        loops: MediaPlayer.Infinite
        autoPlay: true
    }
    VideoOutput {
        id: output
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        visible: player.playing && player.hasVideo
    }
}
