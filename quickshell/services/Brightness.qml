pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// sysfs backlight files don't emit change events, so the brightness keys
// notify us with `qs ipc call brightness refresh` after running brightnessctl.
Singleton {
    id: root

    property real value: 0 // brightnessctl -e4 scale, used by sliders and keys
    property real raw: 0 // linear share of max, what the bar shows
    property bool available: false
    property bool notify: false
    property real target: -1
    signal adjusted

    function refresh(fromKey) {
        notify = notify || fromKey;
        reader.running = true;
    }
    // Coalesces slider drags: at most one brightnessctl runs at a time.
    function set(v) {
        value = Math.max(0.01, Math.min(1, v));
        target = value;
        if (!writer.running)
            flush();
    }
    function flush() {
        writer.command = ["brightnessctl", "-e4", "-n2", "set", Math.round(target * 100) + "%"];
        target = -1;
        writer.running = true;
    }

    Process {
        id: reader
        command: ["brightnessctl", "-e4", "-m"]
        running: true
        stdout: StdioCollector {
            // device,class,current,percent%,max
            onStreamFinished: {
                const f = text.split(",");
                const pct = parseInt(f[3]);
                root.available = !isNaN(pct);
                if (root.available) {
                    root.value = pct / 100;
                    root.raw = parseInt(f[2]) / parseInt(f[4]);
                }
                if (root.notify && root.available)
                    root.adjusted();
                root.notify = false;
            }
        }
    }
    Process {
        id: writer
        onExited: root.target >= 0 ? root.flush() : root.refresh(false)
    }

    IpcHandler {
        target: "brightness"
        function refresh(): void {
            root.refresh(true);
        }
    }
}
