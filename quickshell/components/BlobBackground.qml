import QtQuick
import Caelestia.Blobs
import qs.services

// Liquid background for an attached DropPanel (needs the caelestia-shell package; without it
// this file fails to load and DropPanel keeps its flat rectangle). The bar and the frame edges are
// stand-ins just outside the window, so the panel melts into them and stretches as it moves.
Item {
    id: root

    property var drop // the DropPanel
    readonly property int reach: 100 // how far a stand-in edge extends outside the window

    BlobGroup {
        id: group
        color: drop ? drop.panel.surface : "transparent"
        smoothing: Style.radius
    }
    BlobRect { // bar
        group: group
        x: -root.reach
        y: -root.reach
        width: root.width + 2 * root.reach
        height: root.reach
    }
    BlobRect { // right frame edge
        group: drop?.flushRight ? group : null
        x: root.width
        y: -root.reach
        width: root.reach
        height: root.height + 2 * root.reach
    }
    BlobRect { // bottom frame strip
        group: drop?.side ? group : null
        x: -root.reach
        y: root.height
        width: root.width + 2 * root.reach
        height: root.reach
    }
    BlobRect {
        // Runs on past the edges it is attached to, so the spring's overshoot never opens a gap.
        readonly property int over: 3 * Style.radius
        group: group
        x: drop ? drop.panel.x + drop.slideX : 0
        y: drop ? drop.slideY - over : 0
        width: drop ? drop.panel.width + (drop.flushRight ? over : 0) : 0
        height: drop ? drop.panel.height + over : 0
        radius: Style.radiusPanel
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: drop?.side ? 0 : radius
        bottomRightRadius: drop?.flushRight ? 0 : radius
        deformScale: 0.000015
    }
}
