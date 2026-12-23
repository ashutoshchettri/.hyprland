import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.services
import qs.components

// Center "dynamic island", ported from the old waybar island.sh: clock or the
// playing track; flashes volume, brightness and notifications for a moment;
// privacy icons while the mic is recorded or a video stream is captured.
Seg {
    id: root

    required property ShellScreen screen
    required property color ink
    property string flash: ""
    property string flashIcon: ""
    property bool armed: false

    readonly property var player: Players.active
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string track: [player?.trackTitle, player?.trackArtist].filter(s => s).join(" — ")
    // Same node classes as waybar's privacy module (audio-in / screenshare).
    readonly property var streams: Pipewire.nodes.values.filter(n => n.isStream)
    // Input streams that capture the speaker output (cava, other visualizers) are not the mic.
    readonly property bool micInUse: streams.some(n => n.properties["media.class"] === "Stream/Input/Audio"
        && !["true", true].includes(n.properties["stream.capture.sink"]))
    readonly property bool sharing: streams.some(n => n.properties["media.class"] === "Stream/Input/Video")

    function trunc(s, n) {
        return s.length > n ? s.slice(0, n - 1) + "…" : s;
    }
    function level(v) {
        const n = Math.max(0, Math.min(10, Math.floor((Math.round(v * 100) + 5) / 10)));
        return "▰".repeat(n) + "▱".repeat(10 - n);
    }
    function show(icon, text, ms) {
        if (!armed)
            return;
        flashIcon = icon;
        flash = text;
        flashTimer.interval = ms;
        flashTimer.restart();
    }
    function showVolume() {
        show(Audio.icon, Audio.muted ? `${level(0)}  muted` : `${level(Audio.volume)}  ${Math.round(Audio.volume * 100)}%`, 1500);
    }

    leftPad: 18
    rightPad: micInUse || sharing || Idle.awake ? 10 : 18
    interactive: true
    // Left: dashboard. Middle: play/pause. Scroll: previous/next track.
    onClicked: e => e.button === Qt.MiddleButton ? player?.togglePlaying() : Visibility.toggle("dashboard", screen)
    onWheel: e => e.angleDelta.y > 0 ? player?.previous() : player?.next()
    Accessible.role: Accessible.Button
    Accessible.name: "Dashboard"

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    PwObjectTracker {
        objects: root.streams
    }
    // Skip the "changes" from services settling at startup.
    Timer {
        running: true
        interval: 1500
        onTriggered: root.armed = true
    }
    Timer {
        id: flashTimer
        onTriggered: root.flash = ""
    }
    Connections {
        target: Audio
        function onVolumeChanged() {
            root.showVolume();
        }
        function onMutedChanged() {
            root.showVolume();
        }
    }
    Connections {
        target: Brightness
        function onAdjusted() {
            root.show("brightness_6", `${root.level(Brightness.raw)}  ${Math.round(Brightness.raw * 100)}%`, 1500);
        }
    }
    Connections {
        target: Notifs
        function onReceived(n) {
            if (!Notifs.dnd)
                root.show("notifications", root.trunc([n.summary, n.body].filter(s => s).join(" · ").replace(/\s+/g, " "), 45), 3000);
        }
    }

    Icon {
        visible: root.flash !== ""
        text: root.flashIcon
        font.pixelSize: Style.px(16)
        color: root.ink
    }
    BarText {
        color: root.ink
        text: root.flash || Qt.formatDateTime(clock.date, "hh:mm AP · ddd dd")
    }
    Icon {
        visible: Idle.awake
        text: "coffee"
        font.pixelSize: Style.px(16)
        color: root.ink
    }
    Icon {
        visible: root.sharing
        text: "screen_share"
        font.pixelSize: Style.px(16)
        color: root.ink
    }
    Icon {
        visible: root.micInUse
        text: "mic"
        font.pixelSize: Style.px(16)
        color: root.ink
    }
}
