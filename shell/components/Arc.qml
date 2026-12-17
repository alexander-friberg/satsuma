import QtQuick
import QtQuick.Shapes
import qs.theme

// The launcher arc: a circular segment given by its chord and rise, stroked
// `arcStroke` with round caps. v2 (#97): the inactive peek is a small arc (chord
// `arcPeekChord`, rise `arcPeekRise`) floating above the screen edge, and the same
// arc grows into the active arc (bar-active.md). The stroke is centred on the
// curve; the item's top edge is the apex's outer edge, its bottom the chord's.
Shape {
    id: root

    property real chord: Theme.arcWidth
    property real rise: Theme.arcHeight
    property color color: Theme.outlineInBar
    property real strokeWidth: Theme.arcStroke

    // Circle through the chord ends and the apex.
    readonly property real radius: (root.chord * root.chord / 4 + root.rise * root.rise) / (2 * root.rise)

    // How far the apex rises above a horizontal cut `w` wide (pure, for the peek).
    function riseAt(w: real): real {
        return root.radius - Math.sqrt(root.radius * root.radius - w * w / 4);
    }

    width: root.chord
    height: root.rise + root.strokeWidth
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.color
        strokeWidth: root.strokeWidth
        fillColor: "transparent" // strokes only
        capStyle: ShapePath.RoundCap
        startX: 0
        startY: root.rise + root.strokeWidth / 2

        PathArc {
            x: root.chord
            y: root.rise + root.strokeWidth / 2
            radiusX: root.radius
            radiusY: root.radius
        }
    }
}
