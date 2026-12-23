pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Which drawer is open (at most one), and on which screen.
// Driven by the bar and by `qs ipc call <drawer> toggle`.
Singleton {
    id: root

    property string current: "" // "" or a drawer name: launcher, dashboard, notifications, control, network, bluetooth, relay, power, screenshot, edit, overview
    readonly property bool launcher: current === "launcher"
    readonly property bool dashboard: current === "dashboard"
    readonly property bool notifications: current === "notifications"
    readonly property bool control: current === "control"
    readonly property bool network: current === "network"
    readonly property bool bluetooth: current === "bluetooth"
    readonly property bool relay: current === "relay"
    readonly property bool power: current === "power"
    property string dashTab: "overview" // overview | system | media: which tab the dashboard shows

    property bool settingsOpen: false // the Settings window, separate from the drawers
    property double settingsClearedAt: 0 // when a click outside closed it

    // The click that closes the window by landing outside it must not also reopen it from the gear.
    function toggleSettings() {
        if (!settingsOpen && Date.now() - settingsClearedAt < 300)
            return;
        settingsOpen = !settingsOpen;
    }

    property string launcherMode: "apps" // apps | windows | clipboard | emoji | keybinds | wallpapers | avatar
    property ShellScreen screen: focusedScreen
    // Only Hyprland has focus grabs, and only there does the shell draw its own overview.
    readonly property bool hyprland: !Niri.active && !Mango.active
    readonly property ShellScreen focusedScreen: Quickshell.screens.find(s => s.name === (Niri.active ? Niri.focusedOutput : Mango.active ? Mango.focusedOutput : Hyprland.focusedMonitor?.name)) ?? Quickshell.screens[0]

    // Closes `name` if it is open on that screen, otherwise opens it there.
    function toggle(name, target) {
        // niri and mango have their own overview.
        if (name === "overview" && !hyprland) {
            if (Niri.active)
                Quickshell.execDetached(["niri", "msg", "action", "toggle-overview"]);
            else
                Mango.dispatch("toggleoverview");
            return;
        }
        const s = target ?? focusedScreen;
        if (current === name && screen === s) {
            current = "";
            return;
        }
        screen = s;
        current = name;
    }
    function toggleLauncher(mode) {
        if (launcher && launcherMode === mode) {
            current = "";
            return;
        }
        launcherMode = mode;
        if (!launcher)
            toggle("launcher");
    }
    function closeAll() {
        current = "";
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            root.toggleLauncher("apps");
        }
        function wallpapers(): void {
            root.toggleLauncher("wallpapers");
        }
        function windows(): void {
            root.toggleLauncher("windows");
        }
        function clipboard(): void {
            root.toggleLauncher("clipboard");
        }
        function emoji(): void {
            root.toggleLauncher("emoji");
        }
        function keybinds(): void {
            root.toggleLauncher("keybinds");
        }
        function avatar(): void {
            root.toggleLauncher("avatar");
        }
    }
    IpcHandler {
        target: "dashboard"
        function toggle(): void {
            root.toggle("dashboard");
        }
    }
    IpcHandler {
        target: "power"
        function toggle(): void {
            root.toggle("power");
        }
    }
    IpcHandler {
        target: "notifications"
        function toggle(): void {
            root.toggle("notifications");
        }
    }
    IpcHandler {
        target: "control"
        function toggle(): void {
            root.toggle("control");
        }
    }
    IpcHandler {
        target: "network"
        function toggle(): void {
            root.toggle("network");
        }
    }
    IpcHandler {
        target: "bluetooth"
        function toggle(): void {
            root.toggle("bluetooth");
        }
    }
    IpcHandler {
        target: "relay"
        function toggle(): void {
            root.toggle("relay");
        }
    }
    IpcHandler {
        target: "screenshot"
        function toggle(): void {
            root.toggle("screenshot");
        }
    }
    IpcHandler {
        target: "edit"
        function toggle(): void {
            root.toggle("edit");
        }
    }
    IpcHandler {
        target: "settings"
        function toggle(): void {
            root.toggleSettings();
        }
    }
    IpcHandler {
        target: "overview"
        function toggle(): void {
            root.toggle("overview");
        }
    }
}
