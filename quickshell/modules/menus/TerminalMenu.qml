import qs.services

// Right click on the bar's terminal pill: show, open or exit the dropdown terminals.
ActionMenu {
    readonly property var names: ["Terminal", "Second terminal"]

    title: "Terminal"
    icon: "terminal"
    actions: [
        ...names.map((name, i) => ({
            icon: Terminals.shown === i ? "remove" : Terminals.windows[i] ? "terminal" : "add",
            label: `${Terminals.shown === i ? "Minimize" : Terminals.windows[i] ? "Show" : "Open"} ${name.toLowerCase()}`,
            run: () => Terminals.toggle(i)
        })),
        ...names.map((name, i) => ({
            icon: "close",
            label: `Exit ${name.toLowerCase()}`,
            subtitle: "Stops what runs in it",
            window: Terminals.windows[i],
            run: () => Terminals.windows[i]?.close()
        })).filter(a => a.window)
    ]
}
