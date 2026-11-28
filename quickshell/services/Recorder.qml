pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screen recording with gpu-screen-recorder: the focused monitor plus system
// audio, saved to ~/Videos/Recordings. Stopping sends SIGINT, which makes
// gpu-screen-recorder finish and save the file.
Singleton {
    id: root

    readonly property bool recording: proc.running
    property int elapsed: 0 // seconds
    property string file: ""
    readonly property string dir: (Quickshell.env("XDG_VIDEOS_DIR") || Quickshell.env("HOME") + "/Videos") + "/Recordings"
    readonly property string clock: `${Math.floor(elapsed / 60)}:${String(elapsed % 60).padStart(2, "0")}`

    function start() {
        if (recording)
            return;
        elapsed = 0;
        file = `${dir}/recording_${Qt.formatDateTime(new Date(), "yyMMdd_HHmmss")}.mp4`;
        // exec, so the stop signal reaches gpu-screen-recorder itself
        proc.command = ["sh", "-c", 'mkdir -p "$1" && exec gpu-screen-recorder -w "$2" -f 60 -a default_output -o "$3"',
            "sh", dir, Visibility.focusedScreen.name, file];
        proc.running = true;
    }
    function stop() {
        if (recording)
            proc.signal(2); // SIGINT
    }
    function toggle() {
        recording ? stop() : start();
    }

    Process {
        id: proc
        onExited: Quickshell.execDetached(["sh", "-c",
            'if [ -s "$1" ]; then notify-send -a Recorder "Recording saved" "$1"; else notify-send -a Recorder -u critical "Recording failed" "gpu-screen-recorder exited without a file"; fi',
            "sh", root.file])
    }
    Timer {
        running: root.recording
        interval: 1000
        repeat: true
        onTriggered: root.elapsed++
    }
    IpcHandler {
        target: "recorder"
        function toggle(): void {
            root.toggle();
        }
    }
}
