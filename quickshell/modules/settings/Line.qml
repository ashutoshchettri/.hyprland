import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// One row: name and hint on the left, control on the right, a hairline above all but the first.
Item {
    id: line

    property string label
    property string hint
    default property alias control: slot.data

    Layout.fillWidth: true
    implicitHeight: 68

    Rectangle {
        visible: line.y > 0
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        height: 1
        color: Colors.surfaceContainerHighest
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        spacing: 16
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            StyledText {
                Layout.fillWidth: true
                text: line.label
                font.pixelSize: Style.textBody + 2
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                visible: line.hint !== ""
                text: line.hint
                font.pixelSize: Style.textLabel + 1
                color: Colors.textVariant
                elide: Text.ElideRight
            }
        }
        RowLayout {
            id: slot
            spacing: 8
        }
    }
}
