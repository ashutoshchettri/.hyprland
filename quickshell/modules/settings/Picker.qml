import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// A row that opens into a list of choices.
ColumnLayout {
    id: root

    property string label
    property string value
    property var options: []
    property bool open: false
    signal picked(string value)

    Layout.fillWidth: true
    spacing: 4

    Group {
        Line {
            label: root.label
            hint: root.value
            IconButton {
                icon: root.open ? "expand_less" : "expand_more"
                label: `Choose ${root.label}`
                onClicked: root.open = !root.open
            }
        }
    }
    ListView {
        Layout.fillWidth: true
        implicitHeight: Math.min(contentHeight, 240)
        visible: root.open
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.open ? root.options : []
        delegate: Item {
            id: row
            required property string modelData
            width: ListView.view.width
            implicitHeight: 40
            Choice {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData
                selected: row.modelData === root.value
                onClicked: {
                    // Closing destroys this row: send the pick first.
                    root.picked(row.modelData);
                    root.open = false;
                }
            }
        }
    }
}
