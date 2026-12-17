import QtQuick
import QtQuick.Shapes
import qs.theme

// Pull up / pull down (components.md): two `stroke` strokes with round caps.
// Up = open / expand, down = close / collapse. Flips by rotating, not by swapping.
Item {
    id: root

    // "up" | "down"
    property string direction: "up"
    // Over the bar's dark scrim: outlineInBar (design doc §1.2).
    property bool onScrim: false
    property color color: root.onScrim ? Theme.outlineInBar : Theme.outline
    property real strokeWidth: Theme.stroke
    readonly property bool hovered: mouse.containsMouse
    // Lifted by `chevronHoverLift`; its own hover by default, the owner's hover
    // area otherwise (the arc peek lifts it on hovering the whole peek, #97).
    property bool lifted: root.hovered

    signal clicked

    implicitWidth: Theme.chevronWidth
    implicitHeight: Theme.chevronHeight

    Shape {
        id: glyph

        width: root.width
        height: root.height
        preferredRendererType: Shape.CurveRenderer

        // Hover: lifts (easeEnter) and settles back (easeExit) (bar-inactive.md).
        // One Transition per direction (see Pill.qml for why not a Behavior).
        states: State {
            name: "hovered"
            when: root.lifted
            PropertyChanges { glyph.y: -Theme.chevronHoverLift }
        }
        transitions: [
            Transition {
                to: "hovered"
                NumberAnimation { property: "y"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
            },
            Transition {
                from: "hovered"
                NumberAnimation { property: "y"; duration: Theme.durFast; easing.type: Theme.easeExit }
            }
        ]

        rotation: root.direction === "up" ? 0 : 180
        Behavior on rotation {
            NumberAnimation {
                duration: Theme.durNormal
                easing.type: Theme.easeEnter
                easing.overshoot: Theme.overshoot
            }
        }

        ShapePath {
            id: strokes

            // Inset by half the stroke so the round caps stay inside the box.
            readonly property real inset: root.strokeWidth / 2

            strokeColor: root.color
            strokeWidth: root.strokeWidth
            fillColor: "transparent" // strokes only
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            startX: strokes.inset
            startY: glyph.height - strokes.inset
            PathLine { x: glyph.width / 2; y: strokes.inset }
            PathLine { x: glyph.width - strokes.inset; y: glyph.height - strokes.inset }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
}
