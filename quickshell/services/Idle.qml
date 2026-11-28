pragma Singleton
import QtQuick
import Quickshell

// "Keep awake": while on, each bar window holds an idle inhibitor
// (see Drawers.qml), so hypridle neither dims, locks nor blanks the screen.
Singleton {
    property bool awake: Settings.keepAwake
    onAwakeChanged: Settings.keepAwake = awake
}
