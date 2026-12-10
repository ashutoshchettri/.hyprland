import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.services
import qs.components

// Opened from the power button: the screen dims and a row of round buttons appears in the middle,
// under your avatar and the time. ←/→ (or H/L, Tab) or hover to pick, Enter or click to run,
// 1-6 to pick directly, Esc or a click on the dim area to close.
// Reboot and Shut down ask for a second Enter or click first.
PanelWindow {
    id: root

    readonly property var actions: [
        { icon: "󰌾", label: "Lock", hint: "Lock the screen", cmd: ["loginctl", "lock-session"] },
        { icon: "󰒲", label: "Suspend", hint: "Sleep, and wake on a key press", cmd: ["systemctl", "suspend"] },
        { icon: "󰋊", label: "Hibernate", hint: "Save to disk and power off", cmd: ["systemctl", "hibernate"] },
        { icon: "󰍃", label: "Log out", hint: "End this session", cmd: Niri.active ? ["niri", "msg", "action", "quit", "--skip-confirmation"] : ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { icon: "󰜉", label: "Reboot", hint: "Restart the computer", cmd: ["systemctl", "reboot"], danger: true },
        { icon: "⏻", label: "Shut down", hint: "Power off the computer", cmd: ["systemctl", "poweroff"], danger: true }
    ]
    property int current: 0 // the highlighted button; the first one each time the menu opens
    property int armed: -1 // a dangerous action waiting for its second Enter or click

    // Fixed at creation: mapping the window re-notifies `screen`, so reading it in `open` loops.
    property string screenName: ""
    Component.onCompleted: screenName = screen?.name ?? ""
    readonly property bool open: Visibility.current === "power" && Visibility.screen?.name === screenName
    property real progress: open ? 1 : 0
    Behavior on progress { Anim {} }

    function pick(i) {
        current = i;
        if (actions[i].danger && armed !== i) {
            armed = i;
            return;
        }
        Visibility.closeAll();
        Quickshell.execDetached(actions[i].cmd);
    }
    function move(step) {
        current = (current + step + actions.length) % actions.length;
        armed = -1;
    }

    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    exclusionMode: ExclusionMode.Ignore
    visible: open || progress > 0.001
    color: "transparent"
    WlrLayershell.namespace: "qs-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    onOpenChanged: {
        if (open) {
            current = 0;
            armed = -1;
            keys.forceActiveFocus();
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // Blurred behind the whole screen by the compositor, like the panels.
    BackgroundEffect.blurRegion: Region { item: dim }

    // The dim area: a click anywhere outside the buttons closes the menu.
    Rectangle {
        id: dim
        anchors.fill: parent
        color: Colors.alpha(Colors.surface, Style.panelAlpha)
        opacity: root.progress
        MouseArea {
            anchors.fill: parent
            onPressed: Visibility.closeAll()
        }
    }

    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Visibility.closeAll()
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab || e.key === Qt.Key_L)
                root.move(1);
            else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab || e.key === Qt.Key_H)
                root.move(-1);
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
                root.pick(root.current);
            else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_6)
                root.pick(e.key - Qt.Key_1);
            else
                return;
            e.accepted = true;
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 0
        opacity: root.progress
        scale: 0.94 + 0.06 * root.progress

        ClippingRectangle {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 96
            implicitHeight: 96
            radius: 48
            color: Colors.primaryContainer
            Image {
                id: face
                anchors.fill: parent
                source: Profile.avatar
                cache: false
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 192
                visible: status === Image.Ready
            }
            Icon {
                anchors.centerIn: parent
                visible: face.status !== Image.Ready
                text: "󰀄"
                font.pixelSize: Style.px(48)
                color: Colors.textOnPrimaryContainer
            }
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 16
            text: Profile.name
            font.pixelSize: Style.px(26)
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 4
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM  ·  hh:mm AP")
            color: Colors.textVariant
            font.pixelSize: Style.px(15)
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 56
            spacing: 32

            Repeater {
                model: root.actions
                delegate: ColumnLayout {
                    id: btn
                    required property var modelData
                    required property int index
                    readonly property bool active: root.current === index
                    readonly property color accent: modelData.danger ? Colors.error : Colors.primary

                    spacing: 14
                    scale: active ? 1.08 : 1
                    Behavior on scale { Anim { duration: Style.animFast } }
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.label

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: 96
                        implicitHeight: 96
                        radius: 48
                        color: btn.active ? btn.accent : Colors.surfaceContainerHigh
                        Behavior on color { CAnim {} }
                        Icon {
                            anchors.centerIn: parent
                            text: btn.modelData.icon
                            color: btn.active ? Colors.surface : btn.accent
                            font.pixelSize: Style.px(36)
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: {
                                if (root.current !== btn.index)
                                    root.armed = -1;
                                root.current = btn.index;
                            }
                            onPressed: root.pick(btn.index)
                        }
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: btn.modelData.label
                        font.pixelSize: Style.px(15)
                        color: btn.active ? Colors.text : Colors.textVariant
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: btn.index + 1
                        color: Colors.outline
                        font.pixelSize: Style.px(12)
                    }
                }
            }
        }

        // What the highlighted button does, or the confirmation prompt for a dangerous one.
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 36
            text: root.armed === root.current ? `Press Enter again to ${root.actions[root.current].label.toLowerCase()}` : root.actions[root.current].hint
            color: root.armed === root.current ? Colors.error : Colors.textVariant
            font.pixelSize: Style.px(16)
        }
    }
}
