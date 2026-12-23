import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// One row: name and hint on the left, control on the right. Outer corners of a group are large.
Rectangle {
    id: line

    property string label
    property string hint
    default property alias control: slot.data

    readonly property var rows: parent ? parent.children.filter(c => c.visible && c.implicitHeight > 0) : []
    readonly property int outer: Math.round(20 * Settings.radiusScale)

    Layout.fillWidth: true
    implicitHeight: 64
    color: Colors.surfaceContainerHigh
    topLeftRadius: rows[0] === line ? outer : Style.shapeXS
    topRightRadius: topLeftRadius
    bottomLeftRadius: rows[rows.length - 1] === line ? outer : Style.shapeXS
    bottomRightRadius: bottomLeftRadius

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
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
