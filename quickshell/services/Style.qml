pragma Singleton
import QtQuick
import Quickshell

// Shared sizes, fonts and motion. Colors live in Colors.qml.
Singleton {
    // One font for text and icons: the Nerd Font build carries the glyphs.
    readonly property string font: "JetBrainsMono Nerd Font Propo"

    // Bar segments float barMargin px from the screen edge (= Hyprland gaps_out).
    // 35 = what the old waybar actually rendered (its 26 px slant glyphs stretched the line).
    readonly property int barHeight: 35
    readonly property int barMargin: 6
    readonly property int radius: 20
    readonly property int radiusSmall: 12
    readonly property int spacing: 8
    readonly property int padding: 16
    readonly property int textSize: 13
    readonly property int iconSize: 16

    // Bar and panels are drawn as one flat layer at this opacity; Hyprland blurs
    // what is behind them (layer rule in hypr/conf/rules.lua).
    readonly property real panelOpacity: 0.85

    readonly property int animFast: 160
    readonly property int anim: 320
    readonly property int animSlow: 480
    // Material 3 motion curves, for Easing.BezierSpline
    readonly property list<real> emphasized: [0.05, 0.7, 0.1, 1, 1, 1]
    readonly property list<real> standard: [0.2, 0, 0, 1, 1, 1]
}
