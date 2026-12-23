import QtQuick
import qs.services
import qs.components

Text {
    color: Colors.secondary
    font.family: Style.fontText
    font.pixelSize: Style.px(13)
    font.weight: Font.Medium
    verticalAlignment: Text.AlignVCenter
    Behavior on color { CAnim {} }
}
