import QtQuick
import QtQuick.Layouts
import qs.services

// Flat list row (DESIGN.md §6): icon in a soft pill badge, title and supporting line,
// anything trailing on the right. No card behind it; hover only when it can be clicked.
Rectangle {
    id: root

    property string icon
    property string title
    property string supporting
    property color tint: Colors.primary
    property bool lit: false // badge filled: the thing is on
    property bool interactive: true
    default property alias trailing: end.data
    signal clicked

    Layout.fillWidth: true
    implicitHeight: 56
    radius: height / 2
    color: Colors.alpha(Colors.text, interactive && area.containsMouse ? Style.stateHover : 0)
    opacity: enabled ? 1 : 0.55
    Behavior on color { CAnim {} }
    Accessible.role: interactive ? Accessible.Button : Accessible.StaticText
    Accessible.name: title
    Accessible.onPressAction: root.clicked()

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 12
        spacing: 16
        Badge {
            color: root.lit ? root.tint : Colors.alpha(root.tint, 0.12)
            Icon {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 1 // the font's line box sits glyphs 1px high
                text: root.icon
                color: root.lit ? Colors.textOnPrimary : root.tint
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            StyledText {
                Layout.fillWidth: true
                text: root.title
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                visible: root.supporting !== ""
                text: root.supporting
                font.pixelSize: Style.textLabel
                color: Colors.textVariant
                elide: Text.ElideRight
            }
        }
        RowLayout {
            id: end
            spacing: 8
        }
    }
}
