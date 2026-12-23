import QtQuick
import qs.services
import qs.components

// Settings > Windows: mango's gaps, borders, motion and focus. Fallbacks match mango/conf/.
Page {
    heading: "Windows"

    StyledText {
        visible: !Mango.active
        text: "These settings apply to mango only."
        color: Colors.textVariant
    }
    Group {
        visible: Mango.active
        Tune {
            label: "Gap between windows"
            to: 24
            current: Desktop.get("gap_inner_horizontal", 5)
            unit: " px"
            onPicked: v => Desktop.set({ gap_inner_horizontal: Math.round(v), gap_inner_vertical: Math.round(v) })
        }
        Tune {
            label: "Gap to the frame"
            to: 24
            current: Desktop.get("gap_outer_horizontal", 3)
            unit: " px"
            onPicked: v => Desktop.set({ gap_outer_horizontal: Math.round(v), gap_outer_vertical: Math.round(v) })
        }
        Tune {
            label: "Border width"
            to: 6
            current: Desktop.get("border_px", 0)
            unit: " px"
            onPicked: v => Desktop.set({ border_px: Math.round(v) })
        }
        Tune {
            label: "Window corner radius"
            to: 28
            current: Desktop.get("border_radius", 16)
            unit: " px"
            onPicked: v => Desktop.set({ border_radius: Math.round(v) })
        }
    }
    Group {
        visible: Mango.active
        Toggle {
            label: "Dim unfocused windows"
            key: "dim_enable"
        }
        Toggle {
            label: "Blur"
            key: "blur"
            fallback: 0
        }
        Toggle {
            label: "Focus follows mouse"
            key: "sloppy_focus"
        }
        Toggle {
            label: "Window animations"
            key: "animations"
        }
        Tune {
            label: "Window animation length"
            from: 80
            to: 600
            current: Desktop.get("animation_duration_open", 280)
            unit: " ms"
            onPicked: v => {
                const ms = Math.round(v / 10) * 10;
                Desktop.set({ animation_duration_open: ms, animation_duration_move: ms, animation_duration_close: Math.round(ms * 0.7), animation_duration_tag: Math.round(ms * 1.15) });
            }
        }
    }
}
