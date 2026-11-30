pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam

// Session lock state and authentication. Locking goes through
// `qs ipc call lock lock` (hypridle's lock_cmd, so loginctl lock-session, the
// idle timer, lid close and the power menu all land here). Only a successful
// PAM result unlocks; the password is held just until PAM asks for it.
// The fingerprint button runs a second PAM context on the "relay-unlock"
// service (approve on the phone, see ~/Projects/relay); whichever of the two
// succeeds first unlocks.
Singleton {
    id: root

    property bool locked: false
    property bool busy: false
    property string error: ""
    property int attempts: 0
    property string pending: "" // password waiting for PAM's prompt
    property bool capsLock: false // any keyboard, polled while locked
    readonly property bool phoneWaiting: phone.active

    function lock() {
        error = "";
        attempts = 0;
        locked = true;
        Weather.refresh(); // shown on the lock screen
    }
    function phoneUnlock() {
        if (phone.active)
            return;
        error = "";
        phone.start();
    }
    function unlocked() {
        locked = false;
        error = "";
        attempts = 0;
        if (pam.active)
            pam.abort();
        if (phone.active)
            phone.abort();
    }
    function submit(password) {
        if (busy || password === "")
            return;
        error = "";
        pending = password;
        busy = true;
        pam.start();
    }

    // Hyprland reports Caps Lock per keyboard; poll only while locked.
    Timer {
        running: root.locked
        interval: 500
        repeat: true
        triggeredOnStart: true
        onTriggered: capsProc.running = true
    }
    Process {
        id: capsProc
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.capsLock = JSON.parse(text).keyboards.some(k => k.capsLock);
                } catch (e) {
                    root.capsLock = false;
                }
            }
        }
    }

    PamContext {
        id: pam
        // Same PAM stack hyprlock uses (/etc/pam.d/hyprlock -> "auth include login").
        config: "hyprlock"
        user: Quickshell.env("USER")

        onResponseRequiredChanged: {
            if (responseRequired && root.pending !== "") {
                respond(root.pending);
                root.pending = "";
            }
        }
        onPamMessage: {
            if (messageIsError)
                root.error = message;
        }
        onCompleted: result => {
            root.busy = false;
            root.pending = "";
            if (result === PamResult.Success) {
                root.unlocked();
            } else {
                root.attempts++;
                if (root.error === "")
                    root.error = result === PamResult.MaxTries ? "Too many attempts" : "Wrong password";
            }
        }
        onError: err => {
            root.busy = false;
            root.pending = "";
            root.error = "Authentication error";
        }
    }

    // The phone: relay-unlock waits up to 45 s for an approval.
    PamContext {
        id: phone
        config: "relay-unlock"
        user: Quickshell.env("USER")

        onCompleted: result => {
            if (result === PamResult.Success)
                root.unlocked();
            else if (root.locked)
                root.error = "Not approved on the phone";
        }
        onError: err => {
            if (root.locked)
                root.error = "Phone unlock unavailable";
        }
    }

    IpcHandler {
        target: "lock"
        function lock(): void {
            root.lock();
        }
    }
}
