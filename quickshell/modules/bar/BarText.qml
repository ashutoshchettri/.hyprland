import QtQuick
import qs.services
import qs.components

Text {
    color: Colors.text
    font.family: Style.fontText
    font.pixelSize: Style.px(14)
    verticalAlignment: Text.AlignVCenter
    Behavior on color { CAnim {} }
}
