import QtQuick
import qs.services
import qs.components

Text {
    color: Colors.text
    font.family: Style.font
    font.pixelSize: 14
    verticalAlignment: Text.AlignVCenter
    Behavior on color { CAnim {} }
}
