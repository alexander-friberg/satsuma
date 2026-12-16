import QtQuick
import qs.theme

// The selection / hover outline of list rows and profile tiles
// (components-extended.md): `outline`, `stroke`, `radiusCard`, no fill.
// Selected 1, hovered `opacityHover`, otherwise invisible. The border is always
// there, so the element's size never changes.
Rectangle {
    id: root

    property bool selected: false
    property bool hovered: false
    // False when a RowList draws the selection itself (one sliding outline).
    property bool showSelected: true
    // Over the bar's dark scrim: outlineInBar (design doc §1.2).
    property bool onScrim: false

    color: "transparent" // no fill: the outline only
    radius: Theme.radiusCard
    border.width: Theme.stroke
    border.color: onScrim ? Theme.outlineInBar : Theme.outline
    opacity: 0

    // States name the visible level, so "to a state" says which way the opacity
    // goes: selected 1, hovered opacityHover, otherwise ("") 0. A selected row in
    // a RowList (showSelected false) is in "": the list draws its outline.
    states: [
        State {
            name: "selected"
            when: root.selected && root.showSelected
            PropertyChanges { root.opacity: 1 }
        },
        State {
            name: "hovered"
            when: root.hovered && !root.selected
            PropertyChanges { root.opacity: Theme.opacityHover }
        }
    ]
    // Fading in → easeEnter, fading out → easeExit, one Transition per direction
    // (a conditional easing would use the previous direction's curve). A tie
    // between two matching transitions goes to the first listed: selected →
    // hovered fades out (1 → 0.5), hovered → selected fades in (0.5 → 1).
    transitions: [
        Transition {
            from: "selected"
            NumberAnimation { property: "opacity"; duration: Theme.durFast; easing.type: Theme.easeExit }
        },
        Transition {
            to: "selected"
            NumberAnimation { property: "opacity"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
        },
        Transition {
            to: "hovered"
            NumberAnimation { property: "opacity"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
        },
        Transition {
            from: "hovered"
            NumberAnimation { property: "opacity"; duration: Theme.durFast; easing.type: Theme.easeExit }
        }
    ]
}
