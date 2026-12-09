import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Settings > Interface: roundness, bar size and spacing, transparency, motion.
Page {
    heading: "Interface"

    // One slider row: `from`..`to` mapped onto 0..1, shown as text on the left.
    component Tune: Line {
        id: tune
        property real from: 0
        property real to: 1
        property real current: 0
        property string unit: ""
        property int decimals: 0
        signal picked(real value)
        hint: `${current.toFixed(decimals)}${unit}`
        Slider {
            Layout.preferredWidth: 220
            implicitHeight: 32
            label: tune.label
            value: (tune.current - tune.from) / (tune.to - tune.from)
            onMoved: v => tune.picked(tune.from + v * (tune.to - tune.from))
        }
    }

    Group {
        Tune {
            label: "Roundness"
            from: 0
            to: 1.6
            current: Settings.radiusScale
            decimals: 1
            unit: "×"
            onPicked: v => Settings.radiusScale = Math.round(v * 10) / 10
        }
        Tune {
            label: "Panel opacity"
            hint: "Applies to panels and cards"
            from: 0.5
            to: 1
            current: Settings.panelAlpha
            decimals: 2
            onPicked: v => Settings.panelAlpha = Math.round(v * 20) / 20
        }
        Tune {
            label: "Animation speed"
            from: 0
            to: 2
            current: Settings.animScale
            decimals: 1
            unit: "×"
            onPicked: v => Settings.animScale = Math.round(v * 10) / 10
        }
    }

    Group {
        Tune {
            label: "Bar height"
            from: 28
            to: 52
            current: Settings.barHeight
            unit: " px"
            onPicked: v => Settings.barHeight = Math.round(v)
        }
        Tune {
            label: "Bar margin"
            hint: "Gap between the frame and the bar items and drawers"
            from: 0
            to: 16
            current: Settings.barMargin
            unit: " px"
            onPicked: v => Settings.barMargin = Math.round(v)
        }
        Tune {
            label: "Space between bar items"
            from: 0
            to: 16
            current: Settings.barGap
            unit: " px"
            onPicked: v => Settings.barGap = Math.round(v)
        }
        Line {
            label: "Tray icons"
            hint: "App status icons beside the workspaces"
            M3Switch {
                checked: Settings.showTray
                onToggled: Settings.showTray = !Settings.showTray
            }
        }
    }

    // Tonal button.
    Rectangle {
        Layout.alignment: Qt.AlignLeft
        implicitWidth: resetLabel.implicitWidth + 48
        implicitHeight: 48
        radius: height / 2
        color: Colors.secondaryContainer
        Accessible.role: Accessible.Button
        Accessible.name: "Reset appearance"
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: Colors.text
            opacity: resetMouse.pressed ? Style.statePress : resetMouse.containsMouse ? Style.stateHover : 0
        }
        StyledText {
            id: resetLabel
            anchors.centerIn: parent
            text: "Reset all appearance settings"
            color: Colors.textOnSecondaryContainer
        }
        MouseArea {
            id: resetMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Settings.resetAppearance()
        }
    }
}
