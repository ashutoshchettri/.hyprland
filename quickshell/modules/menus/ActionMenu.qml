import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Small centered menu: a title and a list of actions.
// ↑/↓ or hover to pick, Enter or click to run, 1-9 to run directly, Esc to close.
// Each action: { icon, label, subtitle, run }.
DropPanel {
    id: root

    property string title
    property string icon
    property var actions: []
    property int current: 0

    function run(i) {
        if (i < 0 || i >= actions.length)
            return;
        Visibility.closeAll();
        actions[i].run();
    }

    origin: Item.Center
    spacing: 6
    onOpenChanged: if (open)
        current = 0

    Keys.onPressed: e => {
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab)
            current = (current + 1) % actions.length;
        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab)
            current = (current - 1 + actions.length) % actions.length;
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter)
            run(current);
        else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9)
            run(e.key - Qt.Key_1);
        else
            return;
        e.accepted = true;
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 340
        Layout.bottomMargin: 6
        Layout.leftMargin: 6
        spacing: 12
        Icon {
            Layout.preferredWidth: 28 // fixed slot: the font's glyphs have different widths
            text: root.icon
            color: Colors.primary
            font.pixelSize: Style.px(22)
        }
        StyledText {
            Layout.fillWidth: true
            text: root.title
            font.pixelSize: Style.px(18)
        }
    }

    Repeater {
        model: root.actions
        delegate: Rectangle {
            id: item
            required property var modelData
            required property int index
            readonly property bool active: root.current === index

            Layout.fillWidth: true
            implicitHeight: 58
            radius: Style.radiusSmall
            color: active ? Colors.alpha(Colors.surfaceContainerHigh, 1) : "transparent"
            Behavior on color { CAnim {} }
            Accessible.role: Accessible.Button
            Accessible.name: modelData.label

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 14
                Icon {
                    Layout.preferredWidth: 28
                    text: item.modelData.icon
                    color: item.active ? Colors.primary : Colors.text
                    font.pixelSize: Style.px(20)
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    StyledText {
                        Layout.fillWidth: true
                        text: item.modelData.label
                    }
                    StyledText {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: item.modelData.subtitle ?? ""
                        color: Colors.textVariant
                        font.pixelSize: Style.px(13)
                    }
                }
                StyledText {
                    text: item.index + 1
                    color: Colors.outline
                    font.pixelSize: Style.px(13)
                }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: root.current = item.index
                onClicked: root.run(item.index)
            }
        }
    }
}
