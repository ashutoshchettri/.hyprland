import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import QtQml

// Login screen in the style of the Quickshell lock screen
// (quickshell/modules/lock/LockSurface.qml): blurred wallpaper, a large clock
// with greeting and date in the center, session and power top-right, avatar,
// name and password bottom-right. Colors come from theme.conf(.user).
Rectangle {
    id: root

    readonly property color surfaceContainer: config.surfaceContainer
    readonly property color text: config.text
    readonly property color textVariant: config.textVariant
    readonly property color outline: config.outline
    readonly property color primary: config.primary
    readonly property color primaryContainer: config.primaryContainer
    readonly property color textOnPrimaryContainer: config.textOnPrimaryContainer
    readonly property color tertiary: config.tertiary
    readonly property color error: config.error
    readonly property string font: config.font

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }
    function glyph(code) {
        return String.fromCodePoint(code);
    }

    property int userIndex: Math.max(userModel.lastIndex, 0)
    property int sessionIndex: Math.max(sessionModel.lastIndex, 0)
    property bool busy: false
    property string message: ""
    property int attempts: 0

    readonly property var user: users.count > 0 ? users.objectAt(userIndex) : null
    readonly property var session: sessions.count > 0 ? sessions.objectAt(sessionIndex) : null
    readonly property var time: Qt.formatDateTime(clock.now, "hh mm AP").split(" ")
    readonly property int hour: clock.now.getHours()

    color: "black"

    // Model rows as objects, so the current user and session can be read by index.
    Instantiator {
        id: users
        model: userModel
        delegate: QtObject {
            required property string name
            required property string realName
        }
    }
    Instantiator {
        id: sessions
        model: sessionModel
        delegate: QtObject {
            required property string name
        }
    }

    Timer {
        id: clock
        property date now: new Date()
        interval: 1000
        running: true
        repeat: true
        onTriggered: now = new Date()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false;
            root.attempts++;
            root.message = "Wrong password";
            input.forceActiveFocus();
        }
    }

    function login() {
        if (busy || !user)
            return;
        busy = true;
        message = "";
        sddm.login(user.name, input.text, sessionIndex);
        input.text = "";
    }

    // Background: the wallpaper, already blurred and dimmed by install.sh
    Image {
        anchors.fill: parent
        source: config.background ? Qt.resolvedUrl(config.background) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    // Shade the top and bottom edges so corner text reads on bright wallpapers
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.3) }
            GradientStop { position: 0.3; color: Qt.rgba(0, 0, 0, 0.0) }
            GradientStop { position: 0.7; color: Qt.rgba(0, 0, 0, 0.0) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.35) }
        }
    }

    component Label: Text {
        color: root.text
        font.family: root.font
        font.pixelSize: 16
    }

    component GlyphButton: Label {
        id: button
        property string label
        signal clicked
        font.pixelSize: 20
        color: enabled && (area.containsMouse || activeFocus) ? root.primary : root.text
        Behavior on color { ColorAnimation { duration: 160 } }
        activeFocusOnTab: enabled
        Accessible.role: Accessible.Button
        Accessible.name: label
        Keys.onReturnPressed: clicked()
        Keys.onEnterPressed: clicked()
        Keys.onSpacePressed: clicked()
        MouseArea {
            id: area
            anchors.fill: parent
            anchors.margins: -8
            hoverEnabled: true
            cursorShape: button.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: button.clicked()
        }
    }

    // ---------- top-left: host ----------
    Label {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 36
        text: `${root.glyph(0xF0322)}  ${sddm.hostName}`
        color: root.textVariant
        visible: sddm.hostName !== ""
    }

    // ---------- top-right: session and power ----------
    RowLayout {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 36
        spacing: 22

        GlyphButton {
            text: `${root.glyph(0xF0379)}  ${root.session?.name ?? ""}`
            label: `Session: ${root.session?.name ?? ""}`
            font.pixelSize: 16
            visible: sessions.count > 0
            enabled: sessions.count > 1
            onClicked: root.sessionIndex = (root.sessionIndex + 1) % sessions.count
        }
        GlyphButton {
            text: root.glyph(0xF0904)
            label: "Suspend"
            visible: sddm.canSuspend
            onClicked: sddm.suspend()
        }
        GlyphButton {
            text: root.glyph(0xF0709)
            label: "Restart"
            visible: sddm.canReboot
            onClicked: sddm.reboot()
        }
        GlyphButton {
            text: root.glyph(0xF0425)
            label: "Shut down"
            visible: sddm.canPowerOff
            onClicked: sddm.powerOff()
        }
    }

    // ---------- center: clock ----------
    ColumnLayout {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -60
        spacing: 0

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: root.hour < 5 ? "Good night" : root.hour < 12 ? "Good morning" : root.hour < 18 ? "Good afternoon" : "Good evening"
            color: root.textVariant
            font.pixelSize: 22
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 0
            Label {
                text: root.time[0]
                font.pixelSize: 220
                font.weight: Font.Bold
            }
            Label {
                text: ":"
                font.pixelSize: 220
                font.weight: Font.Bold
                color: root.alpha(root.text, 0.5)
            }
            Label {
                text: root.time[1]
                font.pixelSize: 220
                font.weight: Font.Bold
                color: root.primary
            }
            Label {
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: 46
                Layout.leftMargin: 14
                text: root.time[2] ?? ""
                font.pixelSize: 34
                font.weight: Font.DemiBold
                color: root.primary
            }
        }
        Label {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: -12
            text: Qt.formatDate(clock.now, "dddd, d MMMM yyyy")
            font.pixelSize: 26
        }
    }

    // ---------- bottom-right: user and password ----------
    ColumnLayout {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 56
        width: 380
        spacing: 14

        RowLayout {
            spacing: 16
            Rectangle {
                implicitWidth: 64
                implicitHeight: 64
                radius: 32
                color: root.primaryContainer

                Image {
                    id: face
                    anchors.fill: parent
                    source: root.user ? Qt.resolvedUrl(`faces/${root.user.name}.png`) : ""
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 128
                    visible: false
                }
                Rectangle {
                    id: faceMask
                    anchors.fill: parent
                    radius: width / 2
                    visible: false
                    layer.enabled: true
                }
                MultiEffect {
                    anchors.fill: parent
                    visible: face.status === Image.Ready
                    source: face
                    maskEnabled: true
                    maskSource: faceMask
                }
                Label {
                    anchors.centerIn: parent
                    visible: face.status !== Image.Ready
                    text: "󰀄"
                    font.pixelSize: 34
                    color: root.textOnPrimaryContainer
                }
            }
            ColumnLayout {
                spacing: 0
                GlyphButton {
                    text: root.user ? (root.user.realName || root.user.name) : ""
                    label: `User: ${text}`
                    font.pixelSize: 22
                    font.weight: Font.Bold
                    enabled: users.count > 1
                    onClicked: root.userIndex = (root.userIndex + 1) % users.count
                }
                Label {
                    text: "Log in"
                    color: root.textVariant
                    font.pixelSize: 14
                }
            }
        }

        // Password
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 54
            radius: height / 2
            color: root.alpha(root.surfaceContainer, 0.8)
            border.width: 2
            border.color: root.message !== "" ? root.error : keyboard.capsLock ? root.tertiary : input.activeFocus ? root.primary : root.alpha(root.outline, 0.6)
            Behavior on border.color { ColorAnimation { duration: 160 } }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                spacing: 12
                Label {
                    text: root.busy ? "󰔟" : "󰌾"
                    font.pixelSize: 20
                    color: root.primary
                }
                TextInput {
                    id: input
                    Layout.fillWidth: true
                    focus: true
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    color: root.text
                    font.family: root.font
                    font.pixelSize: 18
                    clip: true
                    enabled: !root.busy
                    Accessible.role: Accessible.EditableText
                    Accessible.name: "Password"
                    Component.onCompleted: forceActiveFocus()
                    onAccepted: root.login()
                    onTextChanged: if (text !== "")
                        root.message = ""

                    Label {
                        anchors.fill: parent
                        visible: input.text === ""
                        text: root.message !== "" ? `${root.message}  ·  ${root.attempts} failed` : root.busy ? "Checking…" : "Enter password"
                        color: root.message !== "" ? root.error : root.outline
                    }
                }
            }
        }

        Label {
            Layout.leftMargin: 6
            visible: keyboard.capsLock
            text: "󰘲  Caps Lock is on"
            color: root.tertiary
            font.pixelSize: 14
        }
    }
}
