import QtQuick
import QtQuick.Layouts
import qs.services

// One block of the dashboard grid: an optional small heading over its content.
Rectangle {
    id: root

    property string icon
    property string heading
    property color ink: Colors.textVariant
    default property alias content: body.data

    Layout.fillHeight: true
    implicitHeight: column.implicitHeight + 32
    radius: Math.round(24 * Settings.radiusScale)
    color: Colors.surfaceContainerHigh

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 16
        spacing: 8

        RowLayout {
            visible: root.heading !== ""
            spacing: 8
            Icon {
                visible: root.icon !== ""
                text: root.icon
                font.pixelSize: Style.px(18)
                color: root.ink
            }
            StyledText {
                text: root.heading
                font.pixelSize: Style.px(13)
                font.weight: Font.Medium
                color: root.ink
            }
        }
        ColumnLayout {
            id: body
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
        }
    }
}
