import QtQuick
import Quickshell.Io
import qs.services
import qs.components

// Settings > Input: mango's keyboard, mouse and touchpad options. Fallbacks match mango/conf/input.conf.
Page {
    id: root
    heading: "Input"

    property var layouts: []

    Process {
        running: true
        command: ["awk", "/^! /{on = $2 == \"layout\"; next} on && NF {print $1}", "/usr/share/X11/xkb/rules/base.lst"]
        stdout: StdioCollector {
            onStreamFinished: root.layouts = text.trim().split("\n").sort()
        }
    }

    StyledText {
        visible: !Mango.active
        text: "These settings apply to mango only."
        color: Colors.textVariant
    }
    Picker {
        visible: Mango.active
        label: "Keyboard layout"
        value: Desktop.get("xkb_rules_layout", "us")
        options: root.layouts
        onPicked: v => Desktop.set({ xkb_rules_layout: v })
    }
    Group {
        visible: Mango.active
        Tune {
            label: "Key repeat rate"
            from: 10
            to: 80
            current: Desktop.get("repeat_rate", 40)
            unit: " per second"
            onPicked: v => Desktop.set({ repeat_rate: Math.round(v) })
        }
        Tune {
            label: "Key repeat delay"
            from: 100
            to: 800
            current: Desktop.get("repeat_delay", 200)
            unit: " ms"
            onPicked: v => Desktop.set({ repeat_delay: Math.round(v / 10) * 10 })
        }
        Toggle {
            label: "Num Lock on at login"
            key: "numlock_on"
        }
    }
    Group {
        visible: Mango.active
        Tune {
            label: "Mouse speed"
            from: -1
            to: 1
            current: Desktop.get("mouse_accel_speed", 0)
            decimals: 1
            onPicked: v => Desktop.set({ mouse_accel_speed: Math.round(v * 10) / 10 })
        }
        Toggle {
            label: "Mouse natural scrolling"
            key: "mouse_natural_scrolling"
            fallback: 0
        }
        Tune {
            label: "Touchpad speed"
            from: -1
            to: 1
            current: Desktop.get("trackpad_accel_speed", 0)
            decimals: 1
            onPicked: v => Desktop.set({ trackpad_accel_speed: Math.round(v * 10) / 10 })
        }
        Tune {
            label: "Touchpad scroll speed"
            from: 0.1
            to: 2
            current: Desktop.get("trackpad_scroll_factor", 0.5)
            decimals: 1
            onPicked: v => Desktop.set({ trackpad_scroll_factor: Math.round(v * 10) / 10 })
        }
        Toggle {
            label: "Tap to click"
            key: "tap_to_click"
        }
        Toggle {
            label: "Touchpad natural scrolling"
            key: "trackpad_natural_scrolling"
        }
        Toggle {
            label: "Disable touchpad while typing"
            key: "trackpad_disable_while_typing"
        }
    }
}
