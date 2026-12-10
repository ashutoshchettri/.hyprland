import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// A settings page: large headline, then its content. Scrolls when the content is taller than the
// pane; when it is shorter, the content fills the pane (so a fillHeight list still gets the room).
Flickable {
    id: root

    property string heading
    default property alias content: body.data

    contentWidth: width
    // The real bottom of the content: wrapping rows (Flow) report too small a height to the layout.
    contentHeight: Math.max(column.height, body.y + body.childrenRect.y + body.childrenRect.height)
    flickableDirection: Flickable.VerticalFlick
    boundsBehavior: Flickable.StopAtBounds
    clip: true

    ColumnLayout {
        id: column
        width: root.width
        height: Math.max(root.height, implicitHeight)
        spacing: 24

        StyledText {
            Layout.topMargin: 8
            text: root.heading
            font.pixelSize: Style.textHeadline
        }
        ColumnLayout {
            id: body
            Layout.fillWidth: true
            spacing: 16
        }
        Item {
            Layout.fillHeight: true
        }
    }
}
