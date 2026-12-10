pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// niri state: workspaces, windows and the focused monitor, read through `niri msg`.
// Every niri event re-reads the lot (a few hundred bytes), so there is no event parsing to keep in step.
// Only runs under niri; under Hyprland `active` is false and nothing here starts.
Singleton {
    id: root

    readonly property bool active: !!Quickshell.env("NIRI_SOCKET")
    property var workspaces: [] // {id, idx, name, output, is_urgent, is_active, ...}
    property var windows: [] // {id, title, app_id, workspace_id, ...}
    property string focusedOutput: ""

    function refresh() {
        wsProc.running = true;
        winProc.running = true;
        outProc.running = true;
    }
    // Focus workspace number `idx` on the monitor `output`.
    function focusWorkspace(output, idx) {
        // focus-monitor warps the pointer to the monitor center, so only use it to cross monitors.
        if (output === focusedOutput)
            Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", String(idx)]);
        else
            Quickshell.execDetached(["sh", "-c", 'niri msg action focus-monitor "$1" && niri msg action focus-workspace "$2"', "sh", output, String(idx)]);
    }
    function focusWindow(id) {
        Quickshell.execDetached(["niri", "msg", "action", "focus-window", "--id", String(id)]);
    }
    function parse(text, fallback) {
        try {
            return JSON.parse(text);
        } catch (e) {
            console.warn(`Niri: unreadable niri msg output: ${e}`);
            return fallback;
        }
    }

    Component.onCompleted: if (active)
        refresh()
    Timer {
        id: debounce
        interval: 50
        onTriggered: root.refresh()
    }
    Process {
        running: root.active
        command: ["niri", "msg", "--json", "event-stream"]
        stdout: SplitParser {
            onRead: debounce.restart()
        }
    }
    Process {
        id: wsProc
        command: ["niri", "msg", "--json", "workspaces"]
        stdout: StdioCollector {
            onStreamFinished: root.workspaces = root.parse(text, root.workspaces)
        }
    }
    Process {
        id: winProc
        command: ["niri", "msg", "--json", "windows"]
        stdout: StdioCollector {
            onStreamFinished: root.windows = root.parse(text, root.windows)
        }
    }
    Process {
        id: outProc
        command: ["niri", "msg", "--json", "focused-output"]
        stdout: StdioCollector {
            onStreamFinished: root.focusedOutput = root.parse(text, {}).name ?? root.focusedOutput
        }
    }
}
