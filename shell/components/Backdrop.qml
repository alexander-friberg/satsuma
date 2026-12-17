import QtQuick
import qs.theme

// Active-state backdrop (bar-active.md → Background; v2 spec §4, #98): `wallpaperDim`
// (black .38) over the whole screen (Hyprland blurs what's behind, #9), plus the
// bottom gradient, transparent → `scrimBar` (black .55), `scrimHeight` 280 high.
// Fills only; the overlay fades it in and out.
Item {
    id: root

    Rectangle {
        anchors.fill: parent
        color: Theme.wallpaperDim
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Theme.scrimHeight
        gradient: Gradient {
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 1; color: Theme.scrimBar }
        }
    }
}
