import QtQuick
import Quickshell.Io
import Quickshell.Widgets
import qs.services
import qs.components

// Thumbnail of an image in the clipboard history. It is decoded into memory only: clipboard
// contents can be private, so no copy is left on disk.
ClippingRectangle {
    id: root

    required property string line // the entry as `cliphist list` prints it

    implicitWidth: 88
    implicitHeight: 50
    radius: Style.shapeS
    color: Colors.surfaceContainerHigh

    Process {
        running: true
        command: ["sh", "-c", 'printf "%s" "$1" | cliphist decode | base64 -w0', "sh", root.line]
        stdout: StdioCollector {
            onStreamFinished: img.source = `data:;base64,${text}`
        }
    }
    Image {
        id: img
        anchors.fill: parent
        asynchronous: true
        cache: false
        fillMode: Image.PreserveAspectCrop
        sourceSize.height: 100 // twice the size, for scaled screens
    }
    Icon {
        anchors.centerIn: parent
        visible: img.status === Image.Error
        text: "󰋩"
        color: Colors.primary
        font.pixelSize: Style.px(22)
    }
}
