import Quickshell
import qs.services

// SUPER+CTRL+E: open a config in the editor (via hypr/scripts/edit-dotfiles.sh).
ActionMenu {
    readonly property string script: Quickshell.env("HOME") + "/.config/hypr/scripts/edit-dotfiles.sh"

    function edit(what) {
        Quickshell.execDetached([script, what]);
    }

    title: "Edit dotfiles"
    icon: "󰏫"
    actions: [
        { icon: "󰕰", label: Mango.active ? "mango" : Niri.active ? "niri" : "Hyprland", subtitle: "Settings, keybinds, rules", run: () => edit(Mango.active ? "mango" : Niri.active ? "niri" : "hypr") },
        { icon: "󰯂", label: "Scripts", subtitle: "Helper scripts", run: () => edit("scripts") },
        { icon: "󰆍", label: "Kitty", subtitle: "Terminal", run: () => edit("kitty") },
        { icon: "󰕮", label: "Quickshell", subtitle: "Bar, launcher, panels", run: () => edit("quickshell") },
        { icon: "󰏘", label: "Matugen", subtitle: "Elara color templates", run: () => edit("matugen") }
    ]
}
