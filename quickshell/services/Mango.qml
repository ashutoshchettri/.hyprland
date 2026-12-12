pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// mango state: monitors with their tags (workspace N = tag N), streamed by `mmsg watch all-monitors`.
// Only runs under mango; elsewhere `active` is false and nothing here starts.
Singleton {
    id: root

    readonly property bool active: !!Quickshell.env("MANGO_INSTANCE_SIGNATURE")
    property var monitors: [] // {name, tags: [{index, is_active, is_urgent, client_count}], ...}

    readonly property string focusedOutput: monitors.find(m => m.active)?.name ?? ""

    // The tag this monitor shows, 0 if unknown.
    function activeTag(output) {
        return monitors.find(m => m.name === output)?.tags.find(t => t.is_active)?.index ?? 0;
    }
    // Tag `id` on any monitor, so a pill is right whichever monitor its workspace lives on.
    function tag(id) {
        return monitors.map(m => m.tags.find(t => t.index === id)).find(t => t && (t.client_count > 0 || t.is_urgent)) ?? null;
    }

    Process {
        running: root.active
        command: ["mmsg", "watch", "all-monitors"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    root.monitors = JSON.parse(line).monitors;
                } catch (e) {
                    console.warn(`Mango: unreadable mmsg output: ${e}`);
                }
            }
        }
    }
}
