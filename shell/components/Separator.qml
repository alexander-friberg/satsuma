import QtQuick
import qs.theme

// The separator rule (v2 spec §6): `strokeDivider` high, in `separator`, with
// `gapAbove` and `gapBelow` of empty space around it (the item is that tall). Card
// title rows, card sections and row groups use it.
Item {
    id: root

    property real gapAbove: 0
    property real gapBelow: 0

    implicitWidth: Theme.cardWidth - 2 * Theme.cardPadding
    implicitHeight: root.gapAbove + Theme.strokeDivider + root.gapBelow

    Rectangle {
        y: root.gapAbove
        width: root.width
        height: Theme.strokeDivider
        color: Theme.separator
    }
}
