import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services
import qs.modules.bar
import qs.modules.dashboard
import qs.modules.launcher
import qs.modules.notifications
import qs.modules.osd
import qs.modules.power
import qs.modules.sysmon

// Per screen: the bar strip, plus one small window per drawer that is only
// mapped while that drawer is visible. Nothing covers the whole screen, so
// Hyprland keeps direct scanout and doesn't composite an extra full-screen
// layer on every frame (noticeable on DP-1, which the NVIDIA GPU drives while
// Hyprland renders on the Intel one).
Scope {
    id: root

    required property ShellScreen modelData
    readonly property bool here: Visibility.screen === modelData
    readonly property bool focused: Visibility.focusedScreen === modelData
    readonly property bool drawerOpen: here && Visibility.current !== ""

    // Clicks on the bar or an open drawer keep it open; anything else closes it.
    HyprlandFocusGrab {
        windows: [barWin, dashWin, launcherWin, powerWin, sysmonWin]
        active: root.drawerOpen
        onCleared: Visibility.closeAll()
    }

    PanelWindow {
        id: barWin
        screen: root.modelData
        anchors.top: true
        anchors.left: true
        anchors.right: true
        implicitHeight: Style.barHeight + Style.barMargin
        exclusiveZone: Style.barHeight + Style.barMargin
        color: "transparent"
        WlrLayershell.namespace: "qs-bar"

        Bar {
            screen: root.modelData
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Style.barMargin
        }
    }

    // Drawers take keyboard focus OnDemand: Exclusive makes Hyprland clear the
    // focus grab the moment it activates.
    PanelWindow {
        id: dashWin
        screen: root.modelData
        anchors.top: true
        margins.top: Style.barMargin
        implicitWidth: dashboard.implicitWidth
        implicitHeight: dashboard.implicitHeight
        visible: dashboard.open || dashboard.panel.visible
        color: "transparent"
        WlrLayershell.namespace: "qs-dashboard"
        exclusionMode: ExclusionMode.Normal // Auto would reserve its own height and push windows down
        WlrLayershell.keyboardFocus: dashboard.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        Dashboard {
            id: dashboard
            anchors.fill: parent
            open: Visibility.dashboard && root.here
        }
    }

    PanelWindow {
        id: sysmonWin
        screen: root.modelData
        anchors.top: true
        anchors.left: true
        margins.top: Style.barMargin
        margins.left: Style.barMargin
        implicitWidth: sysmon.implicitWidth
        implicitHeight: sysmon.implicitHeight
        visible: sysmon.open || sysmon.panel.visible
        color: "transparent"
        WlrLayershell.namespace: "qs-sysmon"
        exclusionMode: ExclusionMode.Normal // Auto would reserve its own height and push windows down
        WlrLayershell.keyboardFocus: sysmon.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        SysMonitor {
            id: sysmon
            anchors.fill: parent
            open: Visibility.sysmon && root.here
        }
    }

    PanelWindow {
        id: powerWin
        screen: root.modelData
        anchors.top: true
        anchors.right: true
        margins.top: Style.barMargin
        margins.right: Style.barMargin
        implicitWidth: power.implicitWidth
        implicitHeight: power.implicitHeight
        visible: power.open || power.panel.visible
        color: "transparent"
        WlrLayershell.namespace: "qs-power"
        exclusionMode: ExclusionMode.Normal // Auto would reserve its own height and push windows down
        WlrLayershell.keyboardFocus: power.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        PowerMenu {
            id: power
            anchors.fill: parent
            open: Visibility.power && root.here
        }
    }

    PanelWindow {
        id: launcherWin
        screen: root.modelData
        exclusionMode: ExclusionMode.Ignore
        // Fixed size: resizing a layer surface every animation frame stutters.
        implicitWidth: launcher.panel.width
        implicitHeight: 600
        visible: launcher.open || launcher.panel.visible
        color: "transparent"
        mask: Region { item: launcher.panel }
        WlrLayershell.namespace: "qs-launcher"
        WlrLayershell.keyboardFocus: launcher.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        Launcher {
            id: launcher
            anchors.fill: parent
            open: Visibility.launcher && root.here
        }
    }

    PanelWindow {
        screen: root.modelData
        anchors.top: true
        anchors.right: true
        implicitWidth: popups.implicitWidth
        implicitHeight: 640
        visible: popups.active && Notifs.popups.length > 0
        color: "transparent"
        mask: Region { item: popups.panel }
        WlrLayershell.namespace: "qs-notifications"
        exclusionMode: ExclusionMode.Normal // Auto would reserve its own height and push windows down

        Popups {
            id: popups
            anchors.fill: parent
            active: root.focused && !Visibility.dashboard
        }
    }

    PanelWindow {
        screen: root.modelData
        anchors.right: true
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 56
        implicitHeight: osd.implicitHeight
        visible: osd.shown || osd.panel.visible
        color: "transparent"
        mask: Region {}
        WlrLayershell.namespace: "qs-osd"

        Osd {
            id: osd
            anchors.fill: parent
            active: root.focused
        }
    }
}
