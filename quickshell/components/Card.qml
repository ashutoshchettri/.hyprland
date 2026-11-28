import QtQuick
import QtQuick.Layouts
import qs.services

Rectangle {
    default property alias content: column.data
    property alias spacing: column.spacing

    implicitWidth: column.implicitWidth + Style.padding * 2
    implicitHeight: column.implicitHeight + Style.padding * 2
    radius: Style.radius
    color: Colors.alpha(Colors.surfaceContainer, Style.cardAlpha)

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: Style.padding
        spacing: 10
    }
}
