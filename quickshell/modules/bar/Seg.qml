import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

// One pill on the bar, floating in the frame's top edge. No hover highlight.
Rectangle {
    id: root

    default property alias content: row.data
    property alias background: backdrop.data // drawn under the content, e.g. the island visualizer
    property int leftPad: 14
    property int rightPad: 14
    property alias spacing: row.spacing
    property bool interactive: false
    property int buttons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton // which clicks the pill takes
    property bool wide: false // icon-only: a fixed-width long pill with the glyph centered
    property color fill: Colors.surfaceContainerHighest
    Behavior on fill { CAnim {} }
    property string tooltip: "" // shown under the pill after a short hover
    signal clicked(var mouse)
    signal wheel(var wheel)

    // Every pill gets the same height and fully rounded ends; icon-only ones are long
    // pills (never circles) of one shared width.
    readonly property int pillSize: Style.barHeight

    // Whole pixels, so pill edges stay crisp.
    implicitWidth: wide ? root.pillSize + 12 : Math.ceil(row.implicitWidth) + leftPad + rightPad
    implicitHeight: root.pillSize
    radius: height / 2
    color: fill

    Item {
        id: backdrop
        anchors.fill: parent
    }
    RowLayout {
        id: row
        x: root.wide ? Math.floor((root.width - width) / 2) : root.leftPad // floor: Nerd glyphs lean right
        anchors.verticalCenterOffset: 1 // the font's line box sits glyphs and digits 1px high
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: root.interactive ? root.buttons : Qt.NoButton
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onContainsMouseChanged: {
            containsMouse && root.tooltip ? tipDelay.restart() : (tipDelay.stop(), tip.visible = false);
        }
        // Acts on press, not on click: while a drawer is open the compositor cancels the pointer
        // grab right after the press, so the release never arrives and no click is emitted.
        onPressed: e => {
            tip.visible = false;
            root.clicked(e);
        }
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
            color: Colors.alpha(Colors.surfaceContainer, 1)
            border.width: 1
            border.color: Colors.surfaceContainerHighest
            StyledText {
                id: tipText
                anchors.centerIn: parent
                text: root.tooltip
                font.pixelSize: Style.px(13)
                textFormat: Text.PlainText
            }
        }
    }
}
