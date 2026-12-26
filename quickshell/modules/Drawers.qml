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

// Per screen: the frame (four edge windows), plus one small window per drawer that is only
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
        windows: [barWin, dashWin, notifWin, controlWin, networkWin, bluetoothWin, relayWin, terminalWin, powerWin, screenshotWin, editWin, overviewWin, launcherWin]
        active: root.drawerOpen && Visibility.hyprland // elsewhere there is no focus grab: the backdrop below catches the click
        onCleared: Visibility.closeAll()
    }

    // niri and mango have no focus grab, so while a drawer is open a transparent layer under it catches the
    // click that should close it. Not mapped on Hyprland (its focus grab above does this).
    PanelWindow {
        screen: root.modelData
        anchors.top: true
        anchors.left: true
        anchors.right: true
        anchors.bottom: true
        margins.top: Style.barStrip
        exclusionMode: ExclusionMode.Ignore
        visible: !Visibility.hyprland && root.drawerOpen
        color: "transparent"
        WlrLayershell.namespace: "qs-backdrop"

        MouseArea {
            anchors.fill: parent
            onPressed: Visibility.closeAll()
        }
    }

    // The frame: bar on top, then three thin edges. Declared in this order so the side windows
    // are arranged between the top and bottom ones, where they draw the inner corners.
    PanelWindow {
        id: barWin
        // Room before the first and after the last item; at least barPad, as above and below them.
        // mango places the sides first, so there this window already starts inside the frame.
        readonly property int inset: Style.gap + Math.max(Style.barPad, width < root.modelData.width ? 0 : Style.frame)
        screen: root.modelData
        anchors.top: true
        anchors.left: true
        anchors.right: true
        implicitHeight: Style.barStrip
        exclusiveZone: Style.barStrip
        color: Colors.surface
        WlrLayershell.namespace: "qs-bar"

        IdleInhibitor {
            window: barWin
            enabled: Idle.awake
        }

        Bar {
            id: bar
            screen: root.modelData
            anchors.fill: parent
            anchors.topMargin: Style.barPad
            anchors.bottomMargin: Style.barPad
            anchors.leftMargin: barWin.inset
            anchors.rightMargin: barWin.inset
        }
    }
    PanelWindow {
        screen: root.modelData
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        visible: Style.frame > 0
        implicitHeight: Style.frame
        exclusiveZone: Style.frame
        color: Colors.surface
        WlrLayershell.namespace: "qs-frame"
    }
    FrameEdge {
        screen: root.modelData
    }
    FrameEdge {
        screen: root.modelData
        onRight: true
    }

    TerminalCorners {
        monitor: root.modelData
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
        tall: true // slides in from the right frame, full height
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
        id: terminalWin
        screen: root.modelData
        name: "terminal"
        alignRight: true
        TerminalMenu {}
    }
    PowerMenu {
        id: powerWin
        screen: root.modelData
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

    PanelWindow {
        id: launcherWin
        screen: root.modelData
        // On top of the bottom frame strip. Fixed size, wide enough for the wallpaper
        // carousel and the fillets: resizing a layer surface every animation frame stutters.
        anchors.bottom: true
        exclusionMode: ExclusionMode.Normal
        implicitWidth: 1100 + 2 * Style.radius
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
        // Compositor blur behind the panel; panelRect.y is animated (not a transform), so the region follows it.
        BackgroundEffect.blurRegion: Region {
            item: launcher.panel
            radius: Style.radius
            // The concave corners where the panel meets the bottom edge are blurred too (a square minus its circle).
            Region {
                x: launcher.panel.x - launcher.fillet; y: launcher.panel.y + launcher.panel.height - launcher.fillet
                width: launcher.fillet; height: launcher.fillet
                Region {
                    x: launcher.panel.x - 2 * launcher.fillet; y: launcher.panel.y + launcher.panel.height - 2 * launcher.fillet
                    width: 2 * launcher.fillet; height: 2 * launcher.fillet
                    shape: RegionShape.Ellipse
                    intersection: Intersection.Subtract
                }
            }
            Region {
                x: launcher.panel.x + launcher.panel.width; y: launcher.panel.y + launcher.panel.height - launcher.fillet
                width: launcher.fillet; height: launcher.fillet
                Region {
                    x: launcher.panel.x + launcher.panel.width; y: launcher.panel.y + launcher.panel.height - 2 * launcher.fillet
                    width: 2 * launcher.fillet; height: 2 * launcher.fillet
                    shape: RegionShape.Ellipse
                    intersection: Intersection.Subtract
                }
            }
        }
        WlrLayershell.namespace: "qs-launcher"
        WlrLayershell.layer: WlrLayer.Overlay // above the click-catching backdrop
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
        exclusionMode: ExclusionMode.Normal
        implicitWidth: 70 // hangs off the right frame edge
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
