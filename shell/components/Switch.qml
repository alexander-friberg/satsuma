import QtQuick
import qs.theme

// Circular on/off/neutral switch (components.md). Controlled: the owner sets
// `checked` from the real state (e.g. Wi-Fi) and flips it on `toggled()`, so the
// switch never drifts from the service it shows. The outline never changes.
Item {
    id: root

    // Bar size (switchSize) or compact size inside cards (switchCompactSize).
    property bool compact: false
    // General switch with no on/off meaning: switchNeutral fill, no ring.
    property bool neutral: false
    property bool checked: false
    // Over the bar's dark scrim: outlineInBar (design doc §1.2).
    property bool onScrim: false

    signal toggled

    readonly property int size: compact ? Theme.switchCompactSize : Theme.switchSize
    readonly property int gap: compact ? Theme.switchCompactGap : Theme.switchGap
    // Light ring: bar size only (compact follows the mockup), never on neutral.
    readonly property bool hasRing: !compact && !neutral

    implicitWidth: size
    implicitHeight: size

    // Outer ring.
    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusSwitch(width)
        color: "transparent" // no fill: the outline only
        border.width: Theme.stroke
        border.color: root.onScrim ? Theme.outlineInBar : Theme.outline
    }

    // Disc: fill plus (bar size) its light ring, drawn as the border.
    Rectangle {
        id: disc

        anchors.centerIn: parent
        width: root.size - 2 * (Theme.stroke + root.gap)
        height: width
        radius: Theme.radiusSwitch(width)
        opacity: root.enabled ? 1 : Theme.opacityDisabled

        color: root.neutral ? Theme.switchNeutral
             : root.checked ? Theme.switchOn
             : Theme.switchOff
        border.width: root.hasRing ? Theme.switchRing : 0
        border.color: root.checked ? Theme.switchOnRing : Theme.switchOffRing

        // Crossfade (always a fade, so always easeExit).
        Behavior on color {
            ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
        }
        Behavior on border.color {
            ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
        }
    }

    // Toggle dip: 1 → scaleToggle (easeExit) → 1 (easeEnter), durFast in total.
    // Plays in neutral mode too; only the color has nothing to crossfade there.
    SequentialAnimation {
        id: dip

        NumberAnimation {
            target: disc
            property: "scale"
            to: Theme.scaleToggle
            duration: Theme.durFast / 2
            easing.type: Theme.easeExit
        }
        NumberAnimation {
            target: disc
            property: "scale"
            to: 1
            duration: Theme.durFast / 2
            easing.type: Theme.easeEnter
            easing.overshoot: Theme.overshoot
        }
    }

    onCheckedChanged: dip.restart()

    // No hover state (Alex, #4): the dip is the feedback.
    MouseArea {
        anchors.fill: parent
        onClicked: root.toggled()
    }
}
