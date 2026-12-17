import QtQuick
import qs.theme

// Ring around a bar icon whose card is open (components.md → Pressed ring,
// context-volume-card.md): `pressedRing` across, `pressedRingStroke`, `outlineInBar`.
// Centre it on the icon; it is larger than the icon and may overflow its parent.
Rectangle {
    width: Theme.pressedRing
    height: Theme.pressedRing
    radius: width / 2
    color: "transparent"
    border.color: Theme.outlineInBar
    border.width: Theme.pressedRingStroke
}
