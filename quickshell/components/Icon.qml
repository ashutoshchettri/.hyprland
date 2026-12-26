import QtQuick
import qs.services

// A Material Symbols name ("wifi"), or a Nerd Font glyph in modules not moved over yet.
Text {
    property bool filled: true
    readonly property bool symbol: /^[a-z0-9_]+$/.test(text)

    color: Colors.text
    font.family: symbol ? "Material Symbols Rounded" : Style.font
    font.pixelSize: Style.iconSize
    // Hinting snaps each glyph's edges on its own, which stretches the wide ones and moves them off center.
    font.hintingPreference: Font.PreferNoHinting
    // Animated between outline and filled; one decimal, so only ten glyph variants get rasterized.
    property real fill: filled ? 1 : 0
    Behavior on fill { Anim { duration: Style.animFast; easing.bezierCurve: Style.effects } }
    // GRAD -25 thins the strokes, which look heavy on a dark background.
    font.variableAxes: symbol ? ({ FILL: Number(fill.toFixed(1)), GRAD: -25 }) : ({})
    // Qt's default renderer draws the variable font's overlapping contours as holes.
    renderType: Text.NativeRendering
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
