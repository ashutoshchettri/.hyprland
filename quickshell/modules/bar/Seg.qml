import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// One pill on the bar. Translucent by default (Hyprland blurs behind it); text
// stays solid. Interactive pills light up on hover.
Item {
    id: root

    default property alias content: row.data
    property alias background: backdrop.data // drawn under the content, e.g. the island visualizer
    property color color: "transparent" // face behind the content, e.g. red for an alert
    readonly property int radius: 8
    property int leftPad: 8
    property int rightPad: 8
    property alias spacing: row.spacing
    property bool interactive: false
    property int buttons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton // which clicks the pill takes
    property bool round: false // icon-only: a fixed-width cell with the glyph centered
    property int iconPillExtra: 2 // extra width around an icon-only glyph
    property string tooltip: "" // shown under the pill after a short hover
    signal clicked(var mouse)
    signal wheel(var wheel)

    // Cells share the bar band's height and sit flush in it; only the face
    // (inset 4px top and bottom) is drawn, and only when colored or hovered.
    // Icon-only cells all share one width so they line up.
    // Whole pixels, so edges stay crisp.
    implicitWidth: round ? Style.barHeight + root.iconPillExtra : Math.ceil(row.implicitWidth) + leftPad + rightPad
    implicitHeight: Style.barHeight

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 4
        anchors.bottomMargin: 4
        radius: root.radius
        color: root.color
        Behavior on color { CAnim {} }
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: Colors.text
            opacity: root.interactive && mouse.containsMouse ? 0.08 : 0
            Behavior on opacity { Anim { duration: Style.animFast } }
        }
    }
    Item {
        id: backdrop
        anchors.fill: parent
    }
    RowLayout {
        id: row
        x: root.round ? Math.round((root.width - width) / 2) : root.leftPad
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: root.interactive ? root.buttons : Qt.NoButton
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onContainsMouseChanged: containsMouse && root.tooltip ? tipDelay.restart() : (tipDelay.stop(), tip.visible = false)
        onPressed: tip.visible = false
        onClicked: e => root.clicked(e)
        onWheel: e => root.wheel(e)
    }

    Timer {
        id: tipDelay
        interval: 500
        onTriggered: {
            tip.visible = mouse.containsMouse;
            tipHide.restart();
        }
    }
    // Safety net: never leave a tooltip up if a hover-leave gets lost.
    Timer {
        id: tipHide
        interval: 4000
        onTriggered: tip.visible = false
    }
    PopupWindow {
        id: tip
        anchor.item: root
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.margins.top: 8
        implicitWidth: tipText.implicitWidth + 24
        implicitHeight: tipText.implicitHeight + 14
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: Style.radiusSmall
            // Pop-ups aren't blurred by Hyprland, so keep this nearly opaque.
            color: Colors.alpha(Colors.surfaceContainer, 0.95)
            border.width: 1
            border.color: Colors.surfaceContainerHighest
            StyledText {
                id: tipText
                anchors.centerIn: parent
                text: root.tooltip
                font.pixelSize: 13
                textFormat: Text.PlainText
            }
        }
    }
}
