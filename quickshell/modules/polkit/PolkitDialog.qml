import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Polkit
import qs.services
import qs.components

// Polkit authentication agent with a themed prompt. Only one agent can
// register per session, so polkit-gnome must not run alongside it.
// The password goes straight to polkit (flow.submit) and the field is cleared.
Scope {
    id: root

    readonly property var flow: agent.flow
    readonly property bool showing: agent.isActive && flow !== null && !flow.isCompleted

    PolkitAgent {
        id: agent
    }

    PanelWindow {
        id: win
        screen: Visibility.focusedScreen
        visible: root.showing
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: card.implicitWidth
        implicitHeight: card.implicitHeight
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-polkit"
        WlrLayershell.keyboardFocus: root.showing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onVisibleChanged: if (visible) {
            input.text = "";
            input.forceActiveFocus();
        }

        Rectangle {
            id: card
            implicitWidth: 440
            implicitHeight: content.implicitHeight + Style.padding * 2
            radius: Style.radius
            color: Colors.alpha(Colors.surface, 0.92)
            border.width: 1
            border.color: Colors.surfaceContainerHighest

            Keys.onEscapePressed: root.flow?.cancelAuthenticationRequest()

            ColumnLayout {
                id: content
                anchors.fill: parent
                anchors.margins: Style.padding
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14
                    Rectangle {
                        implicitWidth: 52
                        implicitHeight: 52
                        radius: 16
                        color: Colors.primaryContainer
                        IconImage {
                            anchors.centerIn: parent
                            implicitSize: 32
                            source: root.flow?.iconName ? Quickshell.iconPath(root.flow.iconName, true) : ""
                            visible: source !== ""
                        }
                        Icon {
                            anchors.centerIn: parent
                            visible: !(root.flow?.iconName && Quickshell.iconPath(root.flow.iconName, true))
                            text: "󰒃"
                            font.pixelSize: 26
                            color: Colors.textOnPrimaryContainer
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        StyledText {
                            text: "Authentication required"
                            font.pixelSize: 18
                            font.weight: Font.Bold
                        }
                        StyledText {
                            Layout.fillWidth: true
                            text: root.flow?.message ?? ""
                            textFormat: Text.PlainText
                            color: Colors.textVariant
                            font.pixelSize: 13
                            wrapMode: Text.Wrap
                        }
                    }
                }

                StyledText {
                    visible: text !== ""
                    text: root.flow?.selectedIdentity ? `Authenticating as ${root.flow.selectedIdentity.displayName ?? root.flow.selectedIdentity}` : ""
                    color: Colors.textVariant
                    font.pixelSize: 13
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 50
                    radius: height / 2
                    color: Colors.alpha(Colors.surfaceContainer, 0.8)
                    border.width: 2
                    border.color: root.flow?.supplementaryIsError ? Colors.error : input.activeFocus ? Colors.primary : Colors.alpha(Colors.outline, 0.6)

                    TextInput {
                        id: input
                        anchors.fill: parent
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: root.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                        passwordCharacter: "●"
                        color: Colors.text
                        font.family: Style.font
                        font.pixelSize: 16
                        clip: true
                        enabled: root.flow?.isResponseRequired ?? false
                        Accessible.role: Accessible.EditableText
                        Accessible.name: root.flow?.inputPrompt || "Password"
                        onAccepted: submitButton.clicked()
                        Keys.onEscapePressed: root.flow?.cancelAuthenticationRequest()

                        StyledText {
                            anchors.fill: parent
                            visible: input.text === ""
                            text: (root.flow?.inputPrompt || "Password").replace(/:\s*$/, "")
                            color: Colors.outline
                        }
                    }
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: root.flow?.supplementaryMessage ?? ""
                    textFormat: Text.PlainText
                    color: root.flow?.supplementaryIsError ? Colors.error : Colors.textVariant
                    font.pixelSize: 13
                    wrapMode: Text.Wrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Item { Layout.fillWidth: true }
                    Rectangle {
                        implicitWidth: cancelText.implicitWidth + 36
                        implicitHeight: 42
                        radius: height / 2
                        color: cancelMouse.containsMouse ? Colors.surfaceContainerHighest : Colors.surfaceContainerHigh
                        Accessible.role: Accessible.Button
                        Accessible.name: "Cancel"
                        StyledText {
                            id: cancelText
                            anchors.centerIn: parent
                            text: "Cancel"
                        }
                        MouseArea {
                            id: cancelMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.flow?.cancelAuthenticationRequest()
                        }
                    }
                    Rectangle {
                        id: submitButton
                        signal clicked
                        implicitWidth: submitText.implicitWidth + 36
                        implicitHeight: 42
                        radius: height / 2
                        color: Colors.primary
                        opacity: input.text !== "" ? 1 : 0.5
                        Accessible.role: Accessible.Button
                        Accessible.name: "Authenticate"
                        onClicked: {
                            if (input.text === "" || !(root.flow?.isResponseRequired ?? false))
                                return;
                            root.flow.submit(input.text);
                            input.text = "";
                        }
                        StyledText {
                            id: submitText
                            anchors.centerIn: parent
                            text: "Authenticate"
                            color: Colors.textOnPrimary
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: submitButton.clicked()
                        }
                    }
                }
            }
        }
    }
}
