pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the brightness card (cards.md → Brightness): compact slider with the value,
// "Night mode" row with a compact switch, and the warmth slider (moon) shown only
// while night mode is on: it opens with durNormal, easeEnter and collapses with
// easeExit (one Transition per direction, see Pill).
Column {
    id: root

    width: Theme.cardWidth - 2 * Theme.cardPadding

    Column {
        width: parent.width
        spacing: Theme.cardItemGap

        Slider {
            width: parent.width
            compact: true
            icon: "sun"
            showValue: true
            value: Brightness.level
            enabled: Brightness.present
            onMoved: v => Brightness.setLevel(v)
        }

        Item {
            width: parent.width
            height: night.height

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Night mode"
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontLabel
                font.weight: Theme.fontWeight
            }

            Switch {
                id: night

                anchors.right: parent.right
                compact: true
                checked: Brightness.nightMode
                onToggled: Brightness.toggleNightMode()
            }
        }
    }

    // The warmth slider with its `cardItemGap` above, so gap and slider open and close
    // together.
    Item {
        id: warmthBox

        // 1 = shown, 0 = collapsed.
        property real reveal: 0

        width: parent.width
        height: (Theme.cardItemGap + warmth.height) * warmthBox.reveal
        visible: warmthBox.reveal > 0
        clip: true
        opacity: warmthBox.reveal

        Slider {
            id: warmth

            y: Theme.cardItemGap
            width: parent.width
            compact: true
            icon: "moon"
            showValue: true
            value: Brightness.warmth
            onMoved: v => Brightness.setWarmth(v)
        }

        states: State {
            name: "shown"
            when: Brightness.nightMode
            PropertyChanges { warmthBox.reveal: 1 }
        }
        transitions: [
            Transition {
                to: "shown"
                NumberAnimation { property: "reveal"; duration: Theme.durNormal; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
            },
            Transition {
                from: "shown"
                NumberAnimation { property: "reveal"; duration: Theme.durNormal; easing.type: Theme.easeExit }
            }
        ]
    }
}
