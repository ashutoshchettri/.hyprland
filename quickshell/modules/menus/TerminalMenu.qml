import qs.services

// Right click on the bar's terminal pill while the dropdown terminal runs.
ActionMenu {
    title: "Terminal"
    icon: "terminal"
    actions: [
        { icon: Terminal.shown ? "remove" : "terminal", label: Terminal.shown ? "Minimize" : "Show", run: () => Terminal.toggle() },
        { icon: "close", label: "Close", subtitle: "Stops what runs in it", run: () => Terminal.close() }
    ]
}
