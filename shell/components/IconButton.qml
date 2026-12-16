import QtQuick
import qs.theme

// Glyph button for shell cards only (components.md): hamburger `menu` and the
// window controls `square`, `minus`, `x`. Drawn in `outline` at a 5 px stroke.
Item {
    id: root

    // "menu" | "square" | "minus" | "x"
    property string glyph: "x"
    // iconCard in the card's title row; iconRow for a notification's dismiss x.
    property int size: Theme.iconCard
    readonly property bool hovered: mouse.containsMouse

    signal clicked

    implicitWidth: size
    implicitHeight: size

    Icon {
        id: icon

        anchors.fill: parent
        name: root.glyph
        size: root.size
        color: Theme.outline
        strokeWidth: Theme.lucideStroke(Theme.stroke, root.size)
        opacity: root.enabled ? 1 : Theme.opacityDisabled

        // Hover: the glyph grows (easeEnter) and settles back (easeExit).
        // One Transition per direction (see Pill.qml for why not a Behavior).
        states: State {
            name: "hovered"
            when: root.hovered
            PropertyChanges { icon.scale: Theme.scaleHoverGlyph }
        }
        transitions: [
            Transition {
                to: "hovered"
                NumberAnimation { property: "scale"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
            },
            Transition {
                from: "hovered"
                NumberAnimation { property: "scale"; duration: Theme.durFast; easing.type: Theme.easeExit }
            }
        ]
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
}
