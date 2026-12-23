pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: root

    // Quickshell can miss a default-device change (e.g. a Bluetooth output going
    // away), leaving defaultAudioSink empty; fall back to the node pactl reports.
    property string defaultSinkName: ""
    property string defaultSourceName: ""
    readonly property PwNode sink: Pipewire.defaultAudioSink ?? Pipewire.nodes.values.find(n => !n.isStream && n.name === defaultSinkName) ?? null
    readonly property PwNode source: Pipewire.defaultAudioSource ?? Pipewire.nodes.values.find(n => !n.isStream && n.name === defaultSourceName) ?? null
    readonly property bool ready: sink?.ready ?? false
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool micMuted: source?.audio?.muted ?? false
    readonly property real micVolume: source?.audio?.volume ?? 0

    // Output devices, and apps currently playing (for the control center).
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    readonly property var streamNodes: Pipewire.nodes.values.filter(n => n.isStream && n.audio)
    readonly property var streams: streamNodes.filter(n => n.properties["media.class"] === "Stream/Output/Audio")

    function setOutput(node) {
        Pipewire.preferredDefaultAudioSink = node;
    }
    function appName(node) {
        const p = node?.properties ?? {};
        return p["application.name"] || p["media.name"] || node?.name || "App";
    }

    // Pipewire nodes don't expose the active port, so ask pactl (with the default
    // device names above); refreshed on card/server events.
    property bool headphones: false

    readonly property string icon: muted ? "volume_off" : volume >= 0.5 ? "volume_up" : volume > 0 ? "volume_down" : "volume_mute"

    // 1.5 matches the `wpctl set-volume -l 1.5` limit used by the volume keys.
    function setVolume(v) {
        if (!sink?.audio)
            return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1.5, v));
    }
    function toggleMute() {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }
    function setMicVolume(v) {
        if (source?.audio)
            source.audio.volume = Math.max(0, Math.min(1, v));
    }
    function toggleMic() {
        if (source?.audio)
            source.audio.muted = !source.audio.muted;
    }

    onSinkChanged: portProc.running = true

    PwObjectTracker {
        objects: [root.sink, root.source, ...root.sinks, ...root.streamNodes]
    }
    Process {
        id: portProc
        running: true
        command: ["sh", "-c", "s=$(pactl get-default-sink); echo \"sink $s\"; echo \"source $(pactl get-default-source)\"; pactl list sinks | awk -v s=\"$s\" '$0 ~ (\"Name: \" s \"$\") {f=1} f && /Active Port:/ {print \"port \" $3; exit}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const get = k => (text.match(new RegExp(`^${k} (.*)$`, "m")) ?? [])[1] ?? "";
                root.defaultSinkName = get("sink");
                root.defaultSourceName = get("source");
                root.headphones = /headphone/i.test(get("port"));
            }
        }
    }
    Process {
        running: true
        command: ["pactl", "subscribe"]
        stdout: SplitParser {
            onRead: line => {
                if (/ on (card|server)/.test(line))
                    portProc.running = true;
            }
        }
    }
}
