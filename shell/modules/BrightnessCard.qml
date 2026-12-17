pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the display card (cards.md → Display; v2 spec §7, #96): the capsule
// slider (`sun`) with its value, a "Night mode" row with a toggle, the warmth
// slider (`moon`) with its value, and the hint under it. The warmth slider is
// always shown, greyed out (`opacityDisabled`) while night mode is off (Alex, #96
// Q2).
Column {
    id: root

    width: Theme.cardWidth - 2 * Theme.cardPadding
    spacing: Theme.cardItemGap

    Slider {
        width: parent.width
        icon: "sun"
        showValue: true
        value: Brightness.level
        enabled: Brightness.present
        onMoved: v => Brightness.setLevel(v)
    }

    Item {
        width: parent.width
        height: Theme.cardControlRowHeight

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Night mode"
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontRow
            font.weight: Theme.fontWeight
        }

        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: Brightness.nightMode
            onToggled: Brightness.toggleNightMode()
        }
    }

    Slider {
        width: parent.width
        icon: "moon"
        showValue: true
        value: Brightness.warmth
        enabled: Brightness.nightMode
        onMoved: v => Brightness.setWarmth(v)

        // Greying out is a fade: easeExit.
        Behavior on opacity {
            NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
        }
    }

    Text {
        width: parent.width
        text: "Warmth shows only while night mode is on."
        wrapMode: Text.Wrap
        color: Theme.textTertiary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontCaption
        font.weight: Theme.fontWeight
    }
}
