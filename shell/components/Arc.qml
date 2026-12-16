import QtQuick
import QtQuick.Shapes
import qs.theme

// The launcher arc (bar-active.md: chord `arcWidth`, rise `arcHeight`, `stroke`,
// `outlineInBar`). The inactive arc peek is the same arc, lowered so only its top
// shows above the screen edge (bar-inactive.md). The stroke is centered on the
// curve; the item's top edge is the apex's outer edge.
Shape {
    id: root

    property real chord: Theme.arcWidth
    property real rise: Theme.arcHeight
    property color color: Theme.outlineInBar

    // Circle through the chord ends and the apex.
    readonly property real radius: (root.chord * root.chord / 4 + root.rise * root.rise) / (2 * root.rise)

    // How far the apex rises above a horizontal cut `w` wide (pure, for the peek).
    function riseAt(w: real): real {
        return root.radius - Math.sqrt(root.radius * root.radius - w * w / 4);
    }

    width: root.chord
    height: root.rise + Theme.stroke
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.color
        strokeWidth: Theme.stroke
        fillColor: "transparent" // strokes only
        capStyle: ShapePath.RoundCap
        startX: 0
        startY: root.rise + Theme.stroke / 2

        PathArc {
            x: root.chord
            y: root.rise + Theme.stroke / 2
            radiusX: root.radius
            radiusY: root.radius
        }
    }
}
