import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.services
import qs.components

Card {
    id: root

    property int month: new Date().getMonth()
    property int year: new Date().getFullYear()

    function shift(delta) {
        const m = month + delta;
        year += Math.floor(m / 12);
        month = ((m % 12) + 12) % 12;
    }

    implicitWidth: 250

    Connections {
        target: Visibility
        function onDashboardChanged() {
            if (!Visibility.dashboard)
                return;
            const now = new Date();
            root.month = now.getMonth();
            root.year = now.getFullYear();
        }
    }

    RowLayout {
        Layout.fillWidth: true
        IconButton {
            icon: "󰅁"
            label: "Previous month"
            size: 26
            onClicked: root.shift(-1)
        }
        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: `${grid.locale.standaloneMonthName(root.month)} ${root.year}`
            font.weight: Font.DemiBold
        }
        IconButton {
            icon: "󰅂"
            label: "Next month"
            size: 26
            onClicked: root.shift(1)
        }
    }

    DayOfWeekRow {
        Layout.fillWidth: true
        locale: grid.locale
        delegate: StyledText {
            required property string shortName
            text: shortName.slice(0, 2)
            horizontalAlignment: Text.AlignHCenter
            color: Colors.textVariant
            font.pixelSize: 11
        }
    }

    MonthGrid {
        id: grid
        Layout.fillWidth: true
        month: root.month
        year: root.year
        locale: Qt.locale()
        spacing: 0

        delegate: Item {
            required property var model
            implicitWidth: 30
            implicitHeight: 28

            Rectangle {
                anchors.centerIn: parent
                width: 26
                height: 26
                radius: 13
                color: parent.model.today ? Colors.primary : "transparent"
            }
            StyledText {
                anchors.centerIn: parent
                text: parent.model.day
                font.pixelSize: 12
                font.weight: parent.model.today ? Font.Bold : Font.Normal
                color: parent.model.today ? Colors.textOnPrimary : parent.model.month === grid.month ? Colors.text : Colors.outline
            }
        }
    }
}
