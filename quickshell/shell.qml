//@ pragma UseQApplication
import QtQuick
import Quickshell
import qs.modules
import qs.modules.lock
import qs.modules.polkit
import qs.services

ShellRoot {
    Variants {
        model: Quickshell.screens
        delegate: Component {
            Drawers {}
        }
    }
    SessionLock {}
    PolkitDialog {}
    // Low-battery notifications run from startup, not on first use.
    Component.onCompleted: BatteryWatch.check()
}
