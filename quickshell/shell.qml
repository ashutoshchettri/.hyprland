//@ pragma UseQApplication
import QtQuick
import Quickshell
import qs.modules
import qs.modules.lock
import qs.modules.polkit
import qs.modules.settings
import qs.services

ShellRoot {
    Variants {
        model: Quickshell.screens
        delegate: Component {
            Drawers {}
        }
    }
    SessionLock {}
    SettingsWindow {}
    PolkitDialog {}
    // Low-battery notifications run from startup, not on first use.
    // Screen time counts from startup too.
    Component.onCompleted: {
        BatteryWatch.check();
        ScreenTime.today();
    }
}
