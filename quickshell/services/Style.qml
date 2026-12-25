pragma Singleton
import QtQuick
import Quickshell

// Shared sizes, fonts and motion. Colors live in Colors.qml.
Singleton {
    // One font for text and icons: the Nerd Font build carries the glyphs.
    readonly property string font: "JetBrainsMono Nerd Font Propo"
    // Text uses the Settings font (Space Grotesk by default); icon glyphs stay on the Nerd Font.
    readonly property string fontText: Settings.fontFamily
    // Text size in px after the user's size setting.
    function px(n) {
        return Math.round(n * Settings.fontScale);
    }

    // The shell is one frame around the screen: the bar is its top edge, the other three are `frame` px thick.
    readonly property int barHeight: Settings.barHeight
    readonly property int barGap: Settings.barGap
    readonly property int frame: Settings.barMargin
    readonly property int gap: Mango.active ? Desktop.get("gap_outer_horizontal", 4) : 5 // the compositor's outer window gap
    readonly property int barPad: 10 // around the pills, so they float inside the frame's top edge (as in Caelestia)
    readonly property int barStrip: barHeight + 2 * barPad
    readonly property int radius: Math.round(16 * Settings.radiusScale) // frame corners and fillets: the same as window rounding (hypr/conf/look.lua)
    readonly property int radiusPanel: Math.round(40 * Settings.radiusScale) // free corners of panels (DESIGN.md §4)
    readonly property int radiusSmall: Math.round(16 * Settings.radiusScale)
    readonly property int spacing: 8
    readonly property int padding: 20
    readonly property int textSize: px(16)
    readonly property int iconSize: px(20)

    // Opaque backgrounds (alpha 1). Lower these to bring translucency back; Hyprland blurs behind (hypr/conf/rules.lua).
    readonly property real panelAlpha: Settings.panelAlpha // panel background
    readonly property real cardAlpha: Settings.panelAlpha // cards and fields on top of a panel

    // Material 3 Expressive shape scale.
    readonly property int shapeXS: Math.round(4 * Settings.radiusScale)
    readonly property int shapeS: Math.round(8 * Settings.radiusScale)
    readonly property int shapeM: Math.round(16 * Settings.radiusScale)
    readonly property int shapeL: Math.round(24 * Settings.radiusScale)
    readonly property int shapeXL: Math.round(40 * Settings.radiusScale)
    // Type scale (px). Emphasized weights are applied where used.
    readonly property int textLabel: px(12)
    readonly property int textBody: px(14)
    readonly property int textTitle: px(18)
    readonly property int textHeadline: px(28)
    // State layers on top of a container (hover / pressed).
    readonly property real stateHover: 0.08
    readonly property real statePress: 0.12

    readonly property int animFast: Math.round(160 * Settings.animScale)
    readonly property int anim: Math.round(320 * Settings.animScale)
    readonly property int animSlow: Math.round(480 * Settings.animScale)
    // Material 3 motion curves, for Easing.BezierSpline
    readonly property list<real> emphasized: [0.05, 0.7, 0.1, 1, 1, 1]
    // Expressive spatial spring: overshoots slightly, then settles. Used for shape and position.
    readonly property list<real> spring: [0.34, 1.3, 0.64, 1, 1, 1]
    // Ease-in-out: eases in and out evenly. (M3 standard, 0.2/0/0/1, front-loads half the travel in the first
    // fifth of the time, which makes big panels slam in and then crawl.)
    readonly property list<real> standard: [0.4, 0, 0.2, 1, 1, 1]
    // Drawers opening and closing: Caelestia's default spatial spring, a small overshoot that settles back.
    readonly property int animDrawer: Math.round(500 * Settings.animScale)
    readonly property list<real> drawerSpring: [0.38, 1.21, 0.22, 1, 1, 1]
    // Fades (color, opacity): no overshoot, and quicker than movement.
    readonly property list<real> effects: [0.34, 0.8, 0.34, 1, 1, 1]
}
