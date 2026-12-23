import QtQuick
import QtQuick.Shapes

// Elara's icon badge (DESIGN.md §4): an octagon with broad soft corners. Drawn as a
// polygon with a thick round-joined outline of the same color, which rounds it.
Item {
    id: root

    property color color

    implicitWidth: 44
    implicitHeight: 44

    // The fill has no alpha and the whole shape is faded instead, so the outline
    // does not show darker where it overlaps the fill.
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        opacity: root.color.a
        layer.enabled: true
        ShapePath {
            fillColor: Qt.rgba(root.color.r, root.color.g, root.color.b, 1)
            strokeColor: fillColor
            strokeWidth: root.width * 0.18
            joinStyle: ShapePath.RoundJoin
            PathPolyline {
                path: {
                    const c = root.width / 2, r = root.width * 0.41;
                    return Array.from({ length: 9 }, (_, i) => Qt.point(c + r * Math.cos(Math.PI * (i + 0.5) / 4), c + r * Math.sin(Math.PI * (i + 0.5) / 4)));
                }
            }
        }
    }
}
