pragma Singleton
import QtQuick
import Quickshell

// Shared sizes, fonts and motion. Colors live in Colors.qml.
Singleton {
    // One font for text and icons: the Nerd Font build carries the glyphs.
    readonly property string font: "JetBrainsMono Nerd Font Propo"

    // The bar is a full-width band; barMargin is the gap drawers keep from the screen sides.
    readonly property int barHeight: 32
    readonly property int barGap: 2
    readonly property int barTab: 12 // how far the center notch hangs below the bar band
    readonly property int barMargin: 6
    readonly property int radius: 24
    readonly property int radiusSmall: 15
    readonly property int spacing: 8
    readonly property int padding: 20
    readonly property int textSize: 16
    readonly property int iconSize: 20

    // Translucency; Hyprland blurs what is behind (layer rule in hypr/conf/rules.lua).
    // Pills and panels get translucent backgrounds so their text stays solid.
    readonly property real panelAlpha: 0.85 // panel background
    readonly property real cardAlpha: 0.55 // cards and fields on top of a panel

    readonly property int animFast: 160
    readonly property int anim: 320
    readonly property int animSlow: 480
    // Material 3 motion curves, for Easing.BezierSpline
    readonly property list<real> emphasized: [0.05, 0.7, 0.1, 1, 1, 1]
    readonly property list<real> standard: [0.2, 0, 0, 1, 1, 1]
}
