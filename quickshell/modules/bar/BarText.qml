import QtQuick
import qs.services
import qs.components

Text {
    color: Colors.text
    font.family: Style.fontText
    font.pixelSize: Style.px(14)
    verticalAlignment: Text.AlignVCenter
    topPadding: 1 // the line box leaves room for descenders, so caps and icons sit ~1px high: nudge them down
    Behavior on color { CAnim {} }
}
