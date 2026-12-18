import QtQuick
import QtQuick.Effects
import qs.theme

// On/off toggle (v2 spec §6 → Toggle; replaces v1's circular Switch, #95): a
// `toggleWidth` × `toggleHeight` track, fully round; a knob `toggleInset`
// inside it with a small shadow. Off: track `fillSelected`, knob `toggleKnobColor`;
// on: track `accent`, knob `textOnAccent` (#125: the palette's accents are light).
// The knob travels with durFast, easeEnter (OutBack); the colours crossfade.
//
// Controlled: the owner sets `checked` from the real state (e.g. Wi-Fi) and flips
// it on `toggled()`, so the toggle never drifts from the service it shows.
Item {
    id: root

    property bool checked: false

    signal toggled

    implicitWidth: Theme.toggleWidth
    implicitHeight: Theme.toggleHeight
    opacity: root.enabled ? 1 : Theme.opacityDisabled

    Rectangle {
        id: track

        anchors.fill: parent
        radius: Theme.radiusSwitch(height)
        color: root.checked ? Theme.accent : Theme.fillSelected

        // Crossfade (always a fade, so always easeExit).
        Behavior on color {
            ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
        }
    }

    Item {
        id: knob

        // Off: left; on: right (travel = width − knob − 2 × inset).
        x: root.checked ? root.width - Theme.toggleInset - Theme.toggleKnob : Theme.toggleInset
        y: Theme.toggleInset
        width: Theme.toggleKnob
        height: Theme.toggleKnob

        // Moving into place: easeEnter either way.
        Behavior on x {
            NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
        }

        RectangularShadow {
            anchors.fill: parent
            offset.y: Theme.toggleShadowY
            blur: Theme.toggleShadowBlur
            radius: width / 2
            color: Theme.toggleShadowColor
        }

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: root.checked ? Theme.textOnAccent : Theme.toggleKnobColor

            Behavior on color {
                ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
