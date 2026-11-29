import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.services
import qs.components

// Month view for the dashboard: month and year with previous / next, weekday
// initials, and the days with today filled in the accent. Weekends are dimmer
// and days of the neighbouring months faint. Jumps back to this month on reset().
ColumnLayout {
    id: root

    property int month: new Date().getMonth()
    property int year: new Date().getFullYear()
    readonly property bool thisMonth: month === new Date().getMonth() && year === new Date().getFullYear()

    function shift(delta) {
        const m = month + delta;
        year += Math.floor(m / 12);
        month = ((m % 12) + 12) % 12;
    }
    function reset() {
        const now = new Date();
        month = now.getMonth();
        year = now.getFullYear();
    }

    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        spacing: 4
        ColumnLayout {
            spacing: 0
            StyledText {
                text: grid.locale.standaloneMonthName(root.month)
                font.pixelSize: 22
                font.weight: Font.Bold
            }
            StyledText {
                text: root.year
                color: Colors.textVariant
                font.pixelSize: 14
            }
        }
        Item { Layout.fillWidth: true }
        IconButton {
            icon: "󰃭"
            label: "Back to this month"
            size: 36
            visible: !root.thisMonth
            fg: Colors.primary
            onClicked: root.reset()
        }
        IconButton {
            icon: "󰅁"
            label: "Previous month"
            size: 36
            onClicked: root.shift(-1)
        }
        IconButton {
            icon: "󰅂"
            label: "Next month"
            size: 36
            onClicked: root.shift(1)
        }
    }

    DayOfWeekRow {
        Layout.fillWidth: true
        Layout.topMargin: 6
        locale: grid.locale
        delegate: StyledText {
            required property string shortName
            required property int day
            text: shortName.slice(0, 2)
            horizontalAlignment: Text.AlignHCenter
            color: day === Qt.Saturday || day === Qt.Sunday ? Colors.outline : Colors.textVariant
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
    }

    MonthGrid {
        id: grid
        Layout.fillWidth: true
        month: root.month
        year: root.year
        locale: Qt.locale()
        spacing: 2

        delegate: Item {
            id: cell
            required property var model
            readonly property bool inMonth: model.month === grid.month
            readonly property bool weekend: model.date.getDay() === 0 || model.date.getDay() === 6
            implicitWidth: 44
            implicitHeight: 40

            Rectangle {
                anchors.centerIn: parent
                width: 36
                height: 36
                radius: 18
                color: cell.model.today ? Colors.primary : "transparent"
            }
            StyledText {
                anchors.centerIn: parent
                text: cell.model.day
                font.pixelSize: 15
                font.weight: cell.model.today ? Font.Bold : Font.Normal
                color: cell.model.today ? Colors.textOnPrimary
                    : !cell.inMonth ? Colors.alpha(Colors.outline, 0.45)
                    : cell.weekend ? Colors.textVariant : Colors.text
            }
        }
    }
}
