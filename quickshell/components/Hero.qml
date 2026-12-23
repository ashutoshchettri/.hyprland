import QtQuick
import QtQuick.Layouts
import qs.services

// The one pink card of a screen (DESIGN.md §6): a label, a big value and an octagon badge.
Rectangle {
    id: root

    property string label
    property string title
    property string icon
    property bool interactive: false
    readonly property color ink: Settings.dark ? Colors.textOnTertiary : Colors.text
    signal clicked

    Layout.fillWidth: true
    implicitHeight: 112
    radius: Style.radiusPanel
    color: Settings.dark ? Colors.tertiary : Colors.tertiaryContainer
    Accessible.role: interactive ? Accessible.Button : Accessible.StaticText
    Accessible.name: `${label} ${title}`
    Accessible.onPressAction: root.clicked()

    MouseArea {
        anchors.fill: parent
        enabled: root.interactive
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 16
        spacing: 12
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            StyledText {
                Layout.fillWidth: true
                text: root.label
                font.pixelSize: Style.textBody
                color: root.ink
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                text: root.title
                font.pixelSize: Style.textHeadline
                color: root.ink
                elide: Text.ElideRight
            }
        }
        SoftOctagon {
            implicitWidth: 80
            implicitHeight: 80
            color: Colors.alpha(Colors.tertiaryContainer, 0.35)
            Icon {
                anchors.centerIn: parent
                text: root.icon
                font.pixelSize: Style.px(32)
                color: root.ink
            }
        }
    }
}
