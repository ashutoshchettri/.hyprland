import QtQuick
import qs.services
import qs.components

Text {
    color: Colors.text
    font.family: Style.fontText
    font.pixelSize: Style.px(14)
    font.weight: Font.Medium
    verticalAlignment: Text.AlignVCenter
    Behavior on color { CAnim {} }
}
