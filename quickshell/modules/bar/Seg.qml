import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import qs.services
import qs.components

// One cell of the bar: a slanted parallelogram (MechaBar style), translucent by
// default (Hyprland blurs behind it); text stays solid. Cells sit in a Row with
// spacing Style.barGap - Style.barSlant so neighbouring slants run parallel.
// Interactive cells light up on hover.
Item {
    id: root

    default property alias content: row.data
    property alias background: backdrop.data // drawn under the content, e.g. the island visualizer
    property color color: Colors.alpha(Colors.surface, Style.panelAlpha)
    property int leftPad: 12
    property int rightPad: 12
    property alias spacing: row.spacing
    property bool interactive: false
    property int buttons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton // which clicks the cell takes
    property bool round: false // icon-only: a fixed-width cell with the glyph centered
    property int iconPillExtra: 12 // extra width around an icon-only glyph
    property bool squareLeft: false // vertical left edge: first cell of the bar
    property bool squareRight: false // vertical right edge: last cell of the bar
    property string tooltip: "" // shown under the cell after a short hover
    signal clicked(var mouse)
    signal wheel(var wheel)

    readonly property int slant: Style.barSlant
    // Inset of the slanted edge at mid-height; content sits clear of it.
    readonly property real edgeL: squareLeft ? 0 : slant / 2
    readonly property real edgeR: squareRight ? 0 : slant / 2

    // Whole pixels, so cell edges stay crisp.
    implicitWidth: round ? Style.barHeight + iconPillExtra + slant : Math.ceil(row.implicitWidth) + leftPad + rightPad + edgeL + edgeR
    implicitHeight: Style.barHeight

    readonly property var outline: [
        Qt.point(squareLeft ? 0 : slant, 0),
        Qt.point(width, 0),
        Qt.point(squareRight ? width : width - slant, height),
        Qt.point(0, height),
        Qt.point(squareLeft ? 0 : slant, 0)
    ]

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillColor: root.color
            PathPolyline { path: root.outline }
        }
        ShapePath {
            strokeWidth: -1
            fillColor: root.interactive && mouse.containsMouse ? Colors.alpha(Colors.text, 0.08) : "transparent"
            Behavior on fillColor { CAnim {} }
            PathPolyline { path: root.outline }
        }
    }
    Item {
        id: backdrop
        anchors.fill: parent
    }
    RowLayout {
        id: row
        x: root.round ? Math.round((root.width - width) / 2) : root.leftPad + root.edgeL
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        // Only the slanted shape takes the mouse, so overlapping neighbours don't steal hover.
        containmentMask: QtObject {
            function contains(p: point): bool {
                const t = p.y / root.height;
                const left = root.squareLeft ? 0 : root.slant * (1 - t);
                const right = root.width - (root.squareRight ? 0 : root.slant * t);
                return p.x >= left && p.x <= right;
            }
        }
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
