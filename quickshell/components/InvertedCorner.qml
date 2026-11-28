import QtQuick
import QtQuick.Shapes
import qs.services

// Concave fillet that blends a panel into the edge it hangs from.
// Drawn for the top-left; rotate 90/180/270 for the other corners.
Shape {
    id: root

    property real size: Style.radius
    property color color: Colors.surface

    width: size
    height: size
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeWidth: -1
        fillColor: root.color
        startX: 0
        startY: 0
        PathLine { x: root.size; y: 0 }
        PathArc {
            x: 0
            y: root.size
            radiusX: root.size
            radiusY: root.size
            direction: PathArc.Counterclockwise
        }
        PathLine { x: 0; y: 0 }
    }
}
