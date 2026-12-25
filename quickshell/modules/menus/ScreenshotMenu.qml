import Quickshell

// Print: pick what to capture. Waits for the menu to fade before capturing.
ActionMenu {
    readonly property string script: Quickshell.env("HOME") + "/.config/hypr/scripts/screenshot.sh"

    function shoot(mode) {
        Quickshell.execDetached(["bash", "-c", 'sleep 0.4; exec "$@"', "_", script, mode]);
    }

    title: "Screenshot"
    icon: "󰹑"
    actions: [
        { icon: "󰍹", label: "Full screen", subtitle: "Capture the whole screen", run: () => shoot("full") },
        { icon: "󰒉", label: "Area or window", subtitle: "Drag a region, or click a window", run: () => shoot("area") },
        { icon: "󰊄", label: "Copy text", subtitle: "Drag a region, its text goes to the clipboard", run: () => shoot("text") }
    ]
}
