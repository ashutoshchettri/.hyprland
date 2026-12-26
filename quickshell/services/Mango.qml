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
    property int focusedTag: 1 // the one focusedOutput shows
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

    // Focus follows the mouse across monitors. mango makes the monitor under the pointer the active one, but can keep
    // the keyboard on the other monitor's window: when the pointer was already resting here (SUPER+1-9, then moving the
    // mouse) or when this monitor is empty. mango does not announce every focus change, so the windows are read afresh.
    property string refocused: "" // the last mismatch acted on: a window that refuses focus is not asked again and again
    function refocus(clients) {
        const focused = clients.find(w => w.is_focused);
        const stale = focused ? focused.monitor !== focusedOutput : clients.some(w => w.is_visible && w.monitor === focusedOutput);
        const mismatch = stale ? `${focused?.id} ${focusedOutput}` : "";
        if (mismatch === refocused || Lock.locked || Visibility.current !== "")
            return;
        refocused = mismatch;
        // Viewing the tag it already shows focuses its top window, or none, and moves nothing. (focusmon does nothing
        // for the monitor that is already active.)
        if (mismatch)
            dispatch(`viewcrossmon,${focusedTag},${focusedOutput}`);
    }
    Timer {
        id: settle
        interval: 30
        onTriggered: clientsProc.running = true
    }
    Process {
        id: clientsProc
        command: ["mmsg", "get", "all-clients"]
        stdout: StdioCollector {
            onStreamFinished: root.read(text, d => root.refocus(d.clients))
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
            onRead: line => root.read(line, d => {
                const m = d.monitors.find(m => m.active);
                root.focusedOutput = m?.name ?? root.focusedOutput;
                root.focusedTag = m?.tags.find(t => t.is_active)?.index ?? root.focusedTag;
                if (d.monitors.length > 1)
                    settle.restart();
            })
        }
    }
}
