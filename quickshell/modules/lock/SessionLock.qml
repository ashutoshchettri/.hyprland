import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// The session lock (ext-session-lock). If the shell dies while locked, the
// compositor keeps the session locked; unlocking only follows a PAM success.
WlSessionLock {
    locked: Lock.locked
    surface: Component {
        LockSurface {}
    }
}
