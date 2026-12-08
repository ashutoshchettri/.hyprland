pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// The paired phone, as relayd (~/Projects/relay) reports it. `elara-link watch`
// prints relayd's status as one JSON line now and after every change, so
// nothing here polls. If relayd is not running, it is retried every few seconds.
Singleton {
    id: root

    property bool running: false // relayd answered
    property var phone: null // {id, name, connected, battery: {level, charging} | null}
    property var pairing: null // {name, code} while a phone asks to pair
    property bool terminal: false // phones may open a shell
    readonly property bool paired: phone !== null
    readonly property bool connected: phone?.connected ?? false
    readonly property int battery: phone?.battery?.level ?? -1
    readonly property bool charging: phone?.battery?.charging ?? false

    // Desktop file chooser, then `elara-link send` with the chosen files.
    function sendFiles() {
        Quickshell.execDetached([Quickshell.shellPath("scripts/relay-send.py")]);
    }
    function setTerminal(on) {
        Quickshell.execDetached(["elara-link", "terminal", on ? "on" : "off"]);
    }
    function answerPairing(accept) {
        Quickshell.execDetached(["elara-link", "pair", accept ? "accept" : "reject"]);
    }

    Process {
        id: watch
        running: true
        command: ["elara-link", "watch"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const s = JSON.parse(line);
                    const devices = s.devices ?? [];
                    root.running = true;
                    root.phone = devices.find(d => d.connected) ?? devices[0] ?? null;
                    root.pairing = s.pairing ?? null;
                    root.terminal = s.terminal ?? false;
                } catch (e) {
                    console.warn(`elara-link watch: unreadable line: ${e}`);
                }
            }
        }
        onRunningChanged: if (!running) {
            root.running = false;
            root.phone = null;
            root.pairing = null;
            retry.start();
        }
    }
    Timer {
        id: retry
        interval: 3000
        onTriggered: watch.running = true
    }
}
