//@ pragma UseQApplication
import QtQuick
import Quickshell
import qs.modules
import qs.modules.lock

ShellRoot {
    Variants {
        model: Quickshell.screens
        delegate: Component {
            Drawers {}
        }
    }
    SessionLock {}
}
