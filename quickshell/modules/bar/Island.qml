import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import qs.services

// Center "dynamic island", ported from the old waybar island.sh: clock or the
// playing track; flashes volume, brightness and notifications for a moment;
// privacy icons while the mic is recorded or a video stream is captured.
Seg {
    id: root

    required property ShellScreen screen
    required property color ink
    property string flash: ""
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
    function show(text, ms) {
        if (!armed)
            return;
        flash = text;
        flashTimer.interval = ms;
        flashTimer.restart();
    }
    function showVolume() {
        show(Audio.muted ? `󰖁  ${level(0)}  muted` : `󰕾  ${level(Audio.volume)}  ${Math.round(Audio.volume * 100)}%`, 1500);
    }

    // The center notch: taller than the band, text centered in the tab.
    implicitHeight: Style.barHeight + Style.barTab
    leftPad: 12
    rightPad: micInUse || sharing || Idle.awake ? 8 : 12
    interactive: true
    tooltip: root.playing && root.track ? `${root.track}  ·  middle-click: play/pause, scroll: skip` : Qt.formatDate(clock.date, "dddd, d MMMM yyyy")
    // Left: dashboard. Middle: play/pause. Scroll: previous/next track.
    onClicked: e => e.button === Qt.MiddleButton ? player?.togglePlaying() : Visibility.toggle("dashboard", screen)
    onWheel: e => e.angleDelta.y > 0 ? player?.previous() : player?.next()
    Accessible.role: Accessible.Button
    Accessible.name: "Dashboard"

    // Faint spectrum behind the text while music plays, clipped to the pill.
    background: ClippingRectangle {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        visible: Cava.values.length > 0

        // Thin sticks spread edge to edge; the pill's rounding trims the ends.
        Row {
            id: sticks
            readonly property int stick: 3
            anchors.fill: parent
            spacing: Cava.values.length > 1 ? (width - Cava.values.length * stick) / (Cava.values.length - 1) : 0
            Repeater {
                model: Cava.values.length
                delegate: Rectangle {
                    required property int index
                    width: sticks.stick
                    height: Math.max(2, root.height * (Cava.values[index] ?? 0) / 100)
                    anchors.bottom: parent.bottom
                    radius: width / 2
                    color: Colors.alpha(root.ink, 0.22)
                }
            }
        }
    }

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
            root.show(`󰃠  ${root.level(Brightness.raw)}  ${Math.round(Brightness.raw * 100)}%`, 1500);
        }
    }
    Connections {
        target: Notifs
        function onReceived(n) {
            if (!Notifs.dnd)
                root.show("󰂚  " + root.trunc([n.summary, n.body].filter(s => s).join(" · ").replace(/\s+/g, " "), 45), 3000);
        }
    }

    BarText {
        color: root.ink
        // Always the clock; the playing track lives in the tooltip.
        text: root.flash || Qt.formatDateTime(clock.date, "ddd dd · hh:mm AP")
    }
    BarText {
        visible: Idle.awake
        text: "󰅶"
        font.pixelSize: 12
        color: root.ink
    }
    BarText {
        visible: root.sharing
        text: "󰍹"
        font.pixelSize: 12
        color: root.ink
    }
    BarText {
        visible: root.micInUse
        text: "󰍬"
        font.pixelSize: 12
        color: root.ink
    }
}
