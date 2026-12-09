import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Settings > Typography: the font for text and the text size.
Page {
    heading: "Typography"

    readonly property var families: Qt.fontFamilies().filter(f => !/nerd font|emoji|symbols|^\./i.test(f))

    Group {
        Line {
            label: "Text size"
            hint: `${Math.round(Settings.fontScale * 100)}%`
            Slider {
                Layout.preferredWidth: 220
                implicitHeight: 32
                label: "Text size"
                value: (Settings.fontScale - 0.8) / 0.6
                onMoved: v => Settings.fontScale = Math.round((0.8 + v * 0.6) * 20) / 20
            }
        }
        Line {
            label: "Font"
            hint: Settings.fontFamily
            Choice {
                text: "Reset to default"
                selected: Settings.fontFamily === "Google Sans Flex"
                onClicked: Settings.fontFamily = "Google Sans Flex"
            }
        }
    }

    // Search and pick from every installed family, each shown in its own face.
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 48
        radius: height / 2
        color: Colors.surfaceContainerHighest
        Icon {
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            text: "󰍉"
            font.pixelSize: Style.px(18)
            color: Colors.textVariant
        }
        TextInput {
            id: search
            anchors.fill: parent
            anchors.leftMargin: 48
            anchors.rightMargin: 20
            verticalAlignment: TextInput.AlignVCenter
            color: Colors.text
            font.family: Style.fontText
            font.pixelSize: Style.textBody + 1
            clip: true
            selectByMouse: true
            Accessible.role: Accessible.EditableText
            Accessible.name: "Search fonts"
            StyledText {
                anchors.fill: parent
                visible: search.text === ""
                text: "Search fonts"
                color: Colors.outline
            }
        }
    }
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 160
        radius: Style.shapeXL
        color: Colors.surfaceContainerHigh
        clip: true

        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: 8
            spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            model: families.filter(f => f.toLowerCase().includes(search.text.toLowerCase()))
            delegate: Rectangle {
                id: row
                required property string modelData
                readonly property bool picked: Settings.fontFamily === modelData
                width: list.width
                implicitHeight: 48
                radius: Style.shapeXL - 8
                color: picked ? Colors.secondaryContainer : "transparent"
                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: Colors.text
                    opacity: rowMouse.containsMouse && !row.picked ? Style.stateHover : 0
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 20
                    text: row.modelData
                    font.family: row.modelData
                    font.pixelSize: Style.textBody + 2
                    color: row.picked ? Colors.textOnSecondaryContainer : Colors.text
                }
                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Settings.fontFamily = row.modelData
                }
            }
        }
    }
}
