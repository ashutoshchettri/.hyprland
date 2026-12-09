pragma Singleton
import QtQuick
import Quickshell

// Shared sizes, fonts and motion. Colors live in Colors.qml.
Singleton {
    // One font for text and icons: the Nerd Font build carries the glyphs.
    readonly property string font: "JetBrainsMono Nerd Font Propo"
    // Text uses Google Sans Flex (Material 3 Expressive); icon glyphs fall back to the Nerd Font through fontconfig.
    readonly property string fontText: "Google Sans Flex"

    // Bar pills float barMargin px from the screen edge (= Hyprland gaps_out).
    readonly property int barHeight: 34
    readonly property int barGap: 6
    readonly property int barMargin: 3
    // Extra space under the bar, on top of Hyprland's gaps_out.
    readonly property int barClearance: 3
    readonly property int radius: 24
    readonly property int radiusSmall: 15
    readonly property int spacing: 8
    readonly property int padding: 20
    readonly property int textSize: 16
    readonly property int iconSize: 20

    // Opaque backgrounds (alpha 1). Lower these to bring translucency back; Hyprland blurs behind (hypr/conf/rules.lua).
    readonly property real panelAlpha: 1 // panel background
    readonly property real cardAlpha: 1 // cards and fields on top of a panel

    // Material 3 Expressive shape scale.
    readonly property int shapeXS: 4
    readonly property int shapeS: 8
    readonly property int shapeM: 12
    readonly property int shapeL: 16
    readonly property int shapeXL: 28
    // Type scale (px). Emphasized weights are applied where used.
    readonly property int textLabel: 12
    readonly property int textBody: 14
    readonly property int textTitle: 18
    readonly property int textHeadline: 28
    // State layers on top of a container (hover / pressed).
    readonly property real stateHover: 0.08
    readonly property real statePress: 0.12

    readonly property int animFast: 160
    readonly property int anim: 320
    readonly property int animSlow: 480
    // Material 3 motion curves, for Easing.BezierSpline
    readonly property list<real> emphasized: [0.05, 0.7, 0.1, 1, 1, 1]
    // Expressive spatial spring: overshoots slightly, then settles. Used for shape and position.
    readonly property list<real> spring: [0.34, 1.3, 0.64, 1, 1, 1]
    readonly property list<real> standard: [0.2, 0, 0, 1, 1, 1]
}
