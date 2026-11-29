import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// Opened from the phone pill: the phone Relay is paired with, a pending
// pairing request, sending files, and whether the phone may open a shell.
DropPanel {
    id: root

    component Switch: Rectangle {
        id: sw
        property bool on
        signal toggled
        implicitWidth: 55
        implicitHeight: 30
        radius: 15
        color: on ? Colors.primary : Colors.surfaceContainerHighest
        Behavior on color { CAnim {} }
        Accessible.role: Accessible.CheckBox
        Accessible.checked: on
        Rectangle {
            width: 22
            height: 22
            radius: 11
            y: 4
            x: sw.on ? parent.width - width - 4 : 4
            color: sw.on ? Colors.textOnPrimary : Colors.textVariant
            Behavior on x { Anim { duration: Style.animFast } }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: sw.toggled()
        }
    }

    component PillButton: Rectangle {
        id: btn
        property string label
        property bool filled
        signal clicked
        Layout.fillWidth: true
        implicitHeight: 44
        radius: height / 2
        color: filled ? (mouse.containsMouse ? Colors.textOnPrimaryContainer : Colors.primary)
            : (mouse.containsMouse ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh)
        Behavior on color { CAnim {} }
        Accessible.role: Accessible.Button
        Accessible.name: label
        StyledText {
            anchors.centerIn: parent
            text: btn.label
            color: btn.filled ? Colors.textOnPrimary : Colors.text
            font.weight: Font.Bold
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    // ---------- the phone ----------
    RowLayout {
        Layout.preferredWidth: 400
        spacing: 14

        Rectangle {
            implicitWidth: 52
            implicitHeight: 52
            radius: 26
            color: Relay.connected ? Colors.primaryContainer : Colors.surfaceContainerHigh
            Icon {
                anchors.centerIn: parent
                text: Relay.connected ? "󰄜" : "󱇱"
                font.pixelSize: 26
                color: Relay.connected ? Colors.textOnPrimaryContainer : Colors.outline
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            StyledText {
                Layout.fillWidth: true
                text: Relay.paired ? Relay.phone.name : "No phone paired"
                font.pixelSize: 18
                font.weight: Font.Bold
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                text: !Relay.running ? "relayd is not running"
                    : !Relay.paired ? "Pair from the Relay app on your phone"
                    : !Relay.connected ? "Not on this network"
                    : Relay.battery >= 0 ? `Connected  ·  ${Relay.charging ? "󰂄" : "󰁹"} ${Relay.battery}%` : "Connected"
                color: Relay.connected ? Colors.primary : Colors.textVariant
                font.pixelSize: 14
                elide: Text.ElideRight
            }
        }
    }

    // ---------- pairing request ----------
    Rectangle {
        Layout.preferredWidth: 400
        visible: Relay.pairing !== null
        implicitHeight: pairColumn.implicitHeight + 32
        radius: Style.radiusSmall
        color: Colors.surfaceContainerHigh

        ColumnLayout {
            id: pairColumn
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10
            StyledText {
                Layout.fillWidth: true
                text: `Pair with ${Relay.pairing?.name ?? ""}?`
                font.weight: Font.Bold
                elide: Text.ElideRight
            }
            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: Relay.pairing ? `${Relay.pairing.code.slice(0, 3)} ${Relay.pairing.code.slice(3)}` : ""
                color: Colors.primary
                font.pixelSize: 34
                font.weight: Font.Bold
                font.family: "monospace"
            }
            StyledText {
                Layout.fillWidth: true
                text: "Pair only if the phone shows the same code."
                color: Colors.textVariant
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                PillButton {
                    label: "Reject"
                    onClicked: Relay.answerPairing(false)
                }
                PillButton {
                    label: "Pair"
                    filled: true
                    onClicked: Relay.answerPairing(true)
                }
            }
        }
    }

    // ---------- actions ----------
    PillButton {
        Layout.preferredWidth: 400
        visible: Relay.connected
        label: "󰈔  Send files to phone"
        onClicked: {
            Visibility.closeAll();
            Relay.sendFiles();
        }
    }

    RowLayout {
        Layout.preferredWidth: 400
        visible: Relay.paired
        spacing: 12
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            StyledText {
                text: "Terminal access"
                font.weight: Font.Bold
            }
            StyledText {
                Layout.fillWidth: true
                text: Relay.terminal ? "The phone can open a shell here (fingerprint required)" : "Off: the phone can't open a shell"
                color: Colors.textVariant
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }
        }
        Switch {
            on: Relay.terminal
            Accessible.name: "Terminal access"
            onToggled: Relay.setTerminal(!Relay.terminal)
        }
    }

    StyledText {
        Layout.preferredWidth: 400
        visible: Relay.connected
        text: "Copying here also copies on the phone. Files from the phone go to ~/Downloads."
        color: Colors.outline
        font.pixelSize: 12
        wrapMode: Text.WordWrap
    }
}
