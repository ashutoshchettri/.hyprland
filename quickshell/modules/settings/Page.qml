import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// A settings page: large headline, then its content.
ColumnLayout {
    property string heading
    default property alias content: body.data

    spacing: 24

    StyledText {
        Layout.topMargin: 8
        text: parent.heading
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
