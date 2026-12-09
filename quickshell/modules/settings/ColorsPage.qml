import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Settings > Colors: where the palette comes from, and the custom palette's seed.
Page {
    heading: "Colors"

    readonly property var swatches: ["#e8707f", "#f08a5d", "#e9c76e", "#a3d17f", "#5fc6b8", "#76aaec", "#8fa8ff", "#c596e3", "#e57fbf", "#8fc7bb", "#b9a99a", "#9aa5a6"]
    readonly property var schemes: [
        { id: "scheme-tonal-spot", label: "Tonal spot" },
        { id: "scheme-vibrant", label: "Vibrant" },
        { id: "scheme-expressive", label: "Expressive" },
        { id: "scheme-neutral", label: "Neutral" },
        { id: "scheme-fidelity", label: "Fidelity" },
        { id: "scheme-content", label: "Content" },
        { id: "scheme-monochrome", label: "Monochrome" },
        { id: "scheme-rainbow", label: "Rainbow" },
        { id: "scheme-fruit-salad", label: "Fruit salad" }
    ]

    Group {
        Line {
            label: "Color source"
            hint: Settings.colorSource === "wallpaper" ? "Taken from the current wallpaper" : "Built from the accent color below"
            Choice {
                text: "Wallpaper"
                selected: Settings.colorSource === "wallpaper"
                onClicked: Settings.colorSource = "wallpaper"
            }
            Choice {
                text: "Custom"
                selected: Settings.colorSource === "custom"
                onClicked: Settings.colorSource = "custom"
            }
        }
        Line {
            label: "Dark theme"
            M3Switch {
                checked: Settings.dark
                onToggled: Settings.dark = !Settings.dark
            }
        }
    }

    Group {
        visible: Settings.colorSource === "custom"

        Line {
            label: "Accent color"
            hint: "Pick a swatch or type a hex value"
            Rectangle {
                implicitWidth: 132
                implicitHeight: 40
                radius: height / 2
                color: Colors.surfaceContainerHighest
                border.width: hex.activeFocus && !hex.valid ? 2 : 0
                border.color: Colors.error
                Rectangle {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: 18
                    height: 18
                    radius: 9
                    color: hex.valid ? hex.text : Settings.accent
                }
                TextInput {
                    id: hex
                    readonly property bool valid: /^#[0-9a-fA-F]{6}$/.test(text)
                    anchors.fill: parent
                    anchors.leftMargin: 40
                    anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter
                    color: Colors.text
                    font.family: Style.fontText
                    font.pixelSize: Style.textBody
                    maximumLength: 7
                    selectByMouse: true
                    clip: true
                    Accessible.role: Accessible.EditableText
                    Accessible.name: "Accent color hex"
                    onTextEdited: if (valid)
                        Settings.accent = text.toLowerCase()
                    // Follow the setting (swatch clicks) unless the user is typing.
                    Binding {
                        target: hex
                        property: "text"
                        value: Settings.accent
                        when: !hex.activeFocus
                    }
                }
            }
        }
        Item {
            Layout.fillWidth: true
            implicitHeight: swatchFlow.implicitHeight + 28
            Flow {
                id: swatchFlow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                spacing: 12
                Repeater {
                    model: swatches
                    delegate: Rectangle {
                        id: sw
                        required property string modelData
                        readonly property bool picked: Settings.accent.toLowerCase() === modelData
                        width: 40
                        height: 40
                        radius: 20
                        color: modelData
                        border.width: picked ? 3 : 0
                        border.color: Colors.text
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: modelData
                        Accessible.checked: picked
                        Icon {
                            anchors.centerIn: parent
                            visible: sw.picked
                            text: "󰄬"
                            font.pixelSize: Style.px(18)
                            color: "#1b1b1b"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Settings.accent = sw.modelData
                        }
                    }
                }
            }
        }
        Item {
            Layout.fillWidth: true
            implicitHeight: schemeFlow.implicitHeight + 28
            Flow {
                id: schemeFlow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                spacing: 8
                Repeater {
                    model: schemes
                    delegate: Choice {
                        required property var modelData
                        text: modelData.label
                        selected: Settings.scheme === modelData.id
                        onClicked: Settings.scheme = modelData.id
                    }
                }
            }
        }
        Line {
            label: "Contrast"
            hint: Settings.contrast === 0 ? "Standard" : (Settings.contrast > 0 ? "Higher" : "Lower")
            Slider {
                Layout.preferredWidth: 220
                implicitHeight: 32
                label: "Contrast"
                value: (Settings.contrast + 1) / 2
                onMoved: v => Settings.contrast = Math.round((v * 2 - 1) * 10) / 10
            }
        }
    }

    // Live preview of the palette in use.
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 72
        radius: Style.shapeXL
        color: Colors.surfaceContainerHigh
        RowLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 8
            Repeater {
                model: [Colors.primary, Colors.primaryContainer, Colors.secondary, Colors.secondaryContainer, Colors.tertiary, Colors.error, Colors.surfaceContainerHighest]
                delegate: Rectangle {
                    required property color modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Style.shapeL
                    color: modelData
                }
            }
        }
    }
}
