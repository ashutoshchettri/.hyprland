import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services
import qs.modules.bar
import qs.modules.bluetooth
import qs.modules.control
import qs.modules.dashboard
import qs.modules.launcher
import qs.modules.menus
import qs.modules.network
import qs.modules.notifications
import qs.modules.osd
import qs.modules.overview
import qs.modules.power
import qs.modules.relay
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
        windows: [barWin, dashWin, notifWin, controlWin, networkWin, bluetoothWin, relayWin, powerWin, sysmonWin, screenshotWin, editWin, overviewWin, launcherWin]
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
        exclusiveZone: Style.barHeight + Style.barMargin + Style.barClearance
        color: "transparent"
        WlrLayershell.namespace: "qs-bar"

        IdleInhibitor {
            window: barWin
            enabled: Idle.awake
        }

        Bar {
            screen: root.modelData
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Style.barMargin
        }
    }

    // Invisible strip down the top-right screen edge: drag it down or inwards to pull
    // the notifications drawer out. Thin, so it only costs the last few pixels there.
    PanelWindow {
        screen: root.modelData
        anchors.top: true
        anchors.right: true
        implicitWidth: 4
        implicitHeight: 120
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-notif-edge"

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            property point start
            onPressed: e => start = Qt.point(e.x, e.y)
            onPositionChanged: e => {
                if (!pressed || (Visibility.notifications && Visibility.screen === root.modelData))
                    return;
                if (e.y - start.y > 40 || start.x - e.x > 40)
                    Visibility.toggle("notifications", root.modelData);
            }
        }
    }

    // Drop-down drawers, one window each (see DrawerWindow.qml).
    DrawerWindow {
        id: dashWin
        screen: root.modelData
        name: "dashboard"
        Dashboard {}
    }
    DrawerWindow {
        id: notifWin
        screen: root.modelData
        name: "notifications"
        alignRight: true
        // Fixed size: resizing a layer surface every animation frame stutters
        // (Clear all collapses the list). Tallest panel: 2 * 20 padding + card 2 * 20
        // + header 35 + spacing 10 + list cap 420 = 545.
        implicitHeight: 560
        NotificationCenter {}
    }
    DrawerWindow {
        id: controlWin
        screen: root.modelData
        name: "control"
        alignRight: true
        ControlCenter {}
    }
    DrawerWindow {
        id: networkWin
        screen: root.modelData
        name: "network"
        alignRight: true
        NetworkPanel {}
    }
    DrawerWindow {
        id: bluetoothWin
        screen: root.modelData
        name: "bluetooth"
        alignRight: true
        BluetoothPanel {}
    }
    DrawerWindow {
        id: relayWin
        screen: root.modelData
        name: "relay"
        alignRight: true
        RelayPanel {}
    }
    DrawerWindow {
        id: powerWin
        screen: root.modelData
        name: "power"
        alignRight: true
        PowerMenu {}
    }
    DrawerWindow {
        id: overviewWin
        screen: root.modelData
        name: "overview"
        centered: true
        Overview {}
    }
    DrawerWindow {
        id: screenshotWin
        screen: root.modelData
        name: "screenshot"
        centered: true
        ScreenshotMenu {}
    }
    DrawerWindow {
        id: editWin
        screen: root.modelData
        name: "edit"
        centered: true
        EditMenu {}
    }
    DrawerWindow {
        id: sysmonWin
        screen: root.modelData
        name: "sysmon"
        alignLeft: true
        SysMonitor {}
    }

    PanelWindow {
        id: launcherWin
        screen: root.modelData
        exclusionMode: ExclusionMode.Ignore
        // Fixed size: resizing a layer surface every animation frame stutters.
        implicitWidth: launcher.panel.width
        implicitHeight: 860
        // Same as DrawerWindow: map first, start the animation once the window has drawn.
        readonly property bool want: Visibility.launcher && root.here
        property bool ready: false
        onWantChanged: want ? (backingWindowVisible && launcherSettle.restart()) : (ready = false)
        onBackingWindowVisibleChanged: backingWindowVisible ? (want && launcherSettle.restart()) : (ready = false)
        Timer {
            id: launcherSettle
            interval: 40
            onTriggered: launcherWin.ready = launcherWin.want
        }
        visible: want || launcher.shown
        color: "transparent"
        mask: Region { item: launcher.panel }
        WlrLayershell.namespace: "qs-launcher"
        WlrLayershell.keyboardFocus: want ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        Launcher {
            id: launcher
            anchors.fill: parent
            open: launcherWin.want && launcherWin.ready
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
        WlrLayershell.namespace: "qs-popups"
        // Lets a click on an inline-reply field take the keyboard, without taking it on every new toast.
        WlrLayershell.keyboardFocus: popups.wantsKeys ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Normal // Auto would reserve its own height and push windows down

        Popups {
            id: popups
            anchors.fill: parent
            active: root.focused && !Visibility.notifications // the center lists them already
        }
    }

    PanelWindow {
        screen: root.modelData
        anchors.right: true
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: 70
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
