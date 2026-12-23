import QtQuick
import QtQuick.Shapes
import qs.services

// Circular progress: `value` is 0..1, `label` sits in the middle.
Item {
    id: root

    property real value: 0
    property string label
    property color tint: Colors.primary

    implicitWidth: 112
    implicitHeight: 112

    component Arc: ShapePath {
        property real sweep
        fillColor: "transparent"
        strokeWidth: 12
        capStyle: ShapePath.RoundCap
        PathAngleArc {
            centerX: root.width / 2
            centerY: root.height / 2
            radiusX: root.width / 2 - 6
            radiusY: radiusX
            startAngle: -90
            sweepAngle: sweep
        }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        Arc { strokeColor: Colors.secondaryContainer; sweep: 360 }
        Arc { strokeColor: root.value > 0 ? root.tint : "transparent"; sweep: 360 * Math.min(1, root.value) }
    }
    StyledText {
        anchors.centerIn: parent
        text: root.label
        font.pixelSize: Style.px(22)
        font.weight: Font.Medium
    }
}
