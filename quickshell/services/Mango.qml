pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// mango state: tags, windows and the focused monitor, streamed by `mmsg watch`, one JSON per line.
// Under other compositors `active` is false and nothing here starts.
Singleton {
    id: root

    readonly property bool active: !!Quickshell.env("MANGO_INSTANCE_SIGNATURE")
    property var tags: [] // [{monitor, tags: [{index, is_active, is_urgent, client_count}]}]
    property var windows: [] // {id, title, appid, monitor, tags: [n], is_focused, ...}
    property string focusedOutput: ""
    // Hidden windows, the last hidden first; the dropdown terminal has its own pill (Terminal.qml).
    readonly property var hidden: windows.filter(w => w.is_minimized && w.appid !== "dropdown")

    function dispatch(command) {
        Quickshell.execDetached(["mmsg", "dispatch", command]);
    }
    // restore_minimized ignores a client id and takes the focused scratchpad, else the last hidden one: focus it first.
    function restore(id) {
        Quickshell.execDetached(["sh", "-c", 'mmsg dispatch "focusid client,$1" && mmsg dispatch restore_minimized', "sh", String(id)]);
    }
    function read(line, use) {
        try {
            use(JSON.parse(line));
        } catch (e) {
            console.warn(`Mango: unreadable mmsg output: ${e}`);
        }
    }

    IpcHandler {
        target: "hidden"
        function restore(): void {
            if (root.hidden.length)
                root.restore(root.hidden[0].id);
        }
    }
    Process {
        running: root.active
        command: ["mmsg", "watch", "all-tags"]
        stdout: SplitParser {
            onRead: line => root.read(line, d => root.tags = d.all_tags)
        }
    }
    Process {
        running: root.active
        command: ["mmsg", "watch", "all-clients"]
        stdout: SplitParser {
            onRead: line => root.read(line, d => root.windows = d.clients)
        }
    }
    Process {
        running: root.active
        command: ["mmsg", "watch", "all-monitors"]
        stdout: SplitParser {
            onRead: line => root.read(line, d => root.focusedOutput = d.monitors.find(m => m.active)?.name ?? root.focusedOutput)
        }
    }
}
