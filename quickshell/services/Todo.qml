pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The dashboard's to-do list, kept in ~/.local/state/quickshell/todo.json.
Singleton {
    id: root

    readonly property var items: adapter.items // [{ text, done }]

    function add(text) {
        if (text.trim() !== "")
            adapter.items = [...adapter.items, { text: text.trim(), done: false }];
    }
    function toggle(index) {
        adapter.items = adapter.items.map((t, i) => i === index ? { text: t.text, done: !t.done } : t);
    }
    function remove(index) {
        adapter.items = adapter.items.filter((t, i) => i !== index);
    }

    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell/todo.json"
        blockLoading: true // so an early add can't overwrite the saved list
        printErrors: false // missing until the first item
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter
            property var items: []
        }
    }
}
