import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.components

// The dashboard's first tab: a 12-column grid of tiles.
ColumnLayout {
    id: root

    readonly property var player: Players.active
    // Width of a tile spanning n of the 12 columns.
    function span(n) {
        return Math.floor((width - 11 * 8) / 12 * n + (n - 1) * 8);
    }
    function reset() {
        calendar.reset();
    }

    spacing: 8

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    RowLayout {
        spacing: 8

        Tile {
            Layout.preferredWidth: root.span(4)
            ColumnLayout {
                spacing: -20
                Repeater {
                    // "hh" is only 12-hour when AP is in the same format string.
                    model: Qt.formatDateTime(clock.date, "hh mm AP").split(" ").slice(0, 2)
                    delegate: StyledText {
                        required property string modelData
                        text: modelData
                        font.pixelSize: Style.px(84)
                        font.weight: Font.DemiBold
                        color: Colors.primary
                    }
                }
            }
            StyledText {
                text: Qt.formatDate(clock.date, "dddd")
                font.pixelSize: Style.px(30)
            }
            StyledText {
                text: Qt.formatDate(clock.date, "d MMMM yyyy")
                color: Colors.textVariant
                font.pixelSize: Style.textLabel
            }
            Item { Layout.fillHeight: true }
        }

        Tile {
            Layout.preferredWidth: root.span(5)
            color: Colors.primaryContainer
            ink: Colors.textOnPrimaryContainer
            heading: Weather.area || "Weather"
            RowLayout {
                spacing: 16
                Icon {
                    text: Weather.ready ? Weather.icon(Weather.code, clock.hours < 6 || clock.hours >= 18) : "cloud"
                    font.pixelSize: Style.px(56)
                    color: Colors.textOnPrimaryContainer
                }
                ColumnLayout {
                    spacing: 0
                    StyledText {
                        text: Weather.ready ? `${Weather.temp}°` : Weather.failed ? "Unavailable" : "Loading…"
                        font.pixelSize: Style.px(30)
                        color: Colors.textOnPrimaryContainer
                    }
                    StyledText {
                        visible: Weather.ready
                        text: `${Weather.desc} · feels ${Weather.feels}°`
                        font.pixelSize: Style.textBody
                        color: Colors.textOnPrimaryContainer
                    }
                }
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                Layout.fillWidth: true
                uniformCellSizes: true
                Repeater {
                    model: Weather.hourly
                    delegate: ColumnLayout {
                        id: slot
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 4
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: `${slot.modelData.hour % 12 || 12} ${slot.modelData.hour < 12 ? "AM" : "PM"}`
                            font.pixelSize: Style.textLabel
                            color: Colors.textOnPrimaryContainer
                        }
                        Icon {
                            Layout.alignment: Qt.AlignHCenter
                            text: Weather.icon(slot.modelData.code, slot.modelData.hour < 6 || slot.modelData.hour >= 18)
                            color: Colors.textOnPrimaryContainer
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: `${slot.modelData.temp}°`
                            font.pixelSize: Style.textLabel
                            color: Colors.textOnPrimaryContainer
                        }
                    }
                }
            }
        }

        Tile {
            Layout.preferredWidth: root.span(3)
            icon: "timer"
            heading: "Focus"
            Ring {
                Layout.alignment: Qt.AlignHCenter
                value: Focus.left / Focus.length
                label: Focus.clock
            }
            Item { Layout.fillHeight: true }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8
                PillButton {
                    icon: Focus.running ? "pause" : "play_arrow"
                    label: Focus.running ? "Pause focus timer" : "Start focus timer"
                    filled: true
                    onClicked: Focus.toggle()
                }
                PillButton {
                    icon: "replay"
                    label: "Reset focus timer"
                    onClicked: Focus.reset()
                }
            }
        }
    }

    RowLayout {
        spacing: 8

        Tile {
            Layout.preferredWidth: root.span(5)
            icon: "music_note"
            heading: "Now playing"
            RowLayout {
                spacing: 16
                ClippingRectangle {
                    implicitWidth: 72
                    implicitHeight: 72
                    radius: Math.round(20 * Settings.radiusScale)
                    color: Colors.secondaryContainer
                    Icon {
                        anchors.centerIn: parent
                        text: "album"
                        font.pixelSize: Style.px(32)
                    }
                    Image {
                        anchors.fill: parent
                        source: root.player?.trackArtUrl ?? ""
                        sourceSize.width: 144
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    StyledText {
                        Layout.fillWidth: true
                        text: root.player ? root.player.trackTitle || "Unknown title" : "Nothing playing"
                        font.pixelSize: Style.textTitle
                        elide: Text.ElideRight
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: root.player?.trackArtist ?? ""
                        font.pixelSize: Style.textLabel
                        color: Colors.textVariant
                        elide: Text.ElideRight
                    }
                }
            }
            Item { Layout.fillHeight: true }
            SeekBar {
                Layout.fillWidth: true
                visible: root.player !== null
                player: root.player
                dim: Colors.textVariant
                fill: Colors.primary
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8
                PillButton {
                    icon: "skip_previous"
                    label: "Previous track"
                    enabled: root.player?.canGoPrevious ?? false
                    onClicked: root.player.previous()
                }
                PillButton {
                    Layout.preferredWidth: 96
                    icon: root.player?.isPlaying ? "pause" : "play_arrow"
                    label: "Play or pause"
                    filled: true
                    enabled: root.player !== null
                    onClicked: root.player.togglePlaying()
                }
                PillButton {
                    icon: "skip_next"
                    label: "Next track"
                    enabled: root.player?.canGoNext ?? false
                    onClicked: root.player.next()
                }
            }
        }

        Tile {
            Layout.preferredWidth: root.span(4)
            MonthCalendar {
                id: calendar
                Layout.fillWidth: true
            }
        }

        Tile {
            Layout.preferredWidth: root.span(3)
            icon: "checklist"
            heading: "To do"
            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: Todo.items
                delegate: RowLayout {
                    id: todo
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 36
                    spacing: 4
                    IconButton {
                        size: 32
                        icon: todo.modelData.done ? "check_circle" : "radio_button_unchecked"
                        label: `Mark ${todo.modelData.text}`
                        fg: Colors.primary
                        onClicked: Todo.toggle(todo.index)
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: todo.modelData.text
                        textFormat: Text.PlainText
                        font.pixelSize: Style.textBody
                        font.strikeout: todo.modelData.done
                        color: todo.modelData.done ? Colors.textVariant : Colors.text
                        elide: Text.ElideRight
                    }
                    IconButton {
                        size: 28
                        icon: "close"
                        label: `Delete ${todo.modelData.text}`
                        fg: Colors.textVariant
                        onClicked: Todo.remove(todo.index)
                    }
                }
            }
            TextField {
                Layout.fillWidth: true
                implicitHeight: 40
                leftPadding: 16
                placeholderText: "Add a task"
                placeholderTextColor: Colors.outline
                color: Colors.text
                font.family: Style.fontText
                font.pixelSize: Style.textBody
                background: Rectangle {
                    radius: height / 2
                    color: Colors.surfaceContainerHighest
                }
                onAccepted: {
                    Todo.add(text);
                    clear();
                }
            }
        }
    }

    RowLayout {
        spacing: 8

        Tile {
            Layout.preferredWidth: root.span(6)
            icon: "smartphone"
            heading: !Relay.paired ? "Phone · not paired" : !Relay.connected ? "Phone · not connected" : Relay.battery >= 0 ? `Phone · ${Relay.battery}%` : "Phone"
            RowLayout {
                spacing: 8
                PillButton {
                    icon: "upload_file"
                    text: "Send file"
                    filled: true
                    enabled: Relay.connected
                    onClicked: {
                        Visibility.current = "";
                        Relay.sendFiles();
                    }
                }
                PillButton {
                    icon: "open_in_new"
                    text: "Open phone"
                    enabled: Relay.paired
                    onClicked: Visibility.toggle("relay")
                }
            }
        }

        Tile {
            Layout.preferredWidth: root.span(6)
            icon: "hourglass_top"
            heading: `Screen time today · ${ScreenTime.fmt(ScreenTime.total)}`
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 8
                radius: 4
                color: Colors.secondaryContainer
                Rectangle {
                    width: parent.width * (ScreenTime.top[0]?.[1] ?? 0) / Math.max(1, ScreenTime.total)
                    height: parent.height
                    radius: 4
                    color: Colors.primary
                }
            }
            StyledText {
                Layout.fillWidth: true
                text: ScreenTime.total === 0 ? "Counting from now" : ScreenTime.top.slice(0, 3).map(a => `${a[0].split(".").pop()} ${ScreenTime.fmt(a[1])}`).join(" · ")
                font.pixelSize: Style.textLabel
                color: Colors.textVariant
                elide: Text.ElideRight
            }
        }
    }
}
