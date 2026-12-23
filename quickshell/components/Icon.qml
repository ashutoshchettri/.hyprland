import QtQuick
import qs.services

// A Material Symbols name ("wifi"), or a Nerd Font glyph in modules not moved over yet.
Text {
    property bool filled: true
    readonly property bool symbol: /^[a-z0-9_]+$/.test(text)

    color: Colors.text
    font.family: symbol ? "Material Symbols Rounded" : Style.font
    font.pixelSize: Style.iconSize
    font.variableAxes: symbol ? ({ FILL: filled ? 1 : 0, opsz: Math.max(20, Math.min(48, font.pixelSize)) }) : ({})
    // Qt's default renderer draws the variable font's overlapping contours as holes.
    renderType: Text.NativeRendering
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
