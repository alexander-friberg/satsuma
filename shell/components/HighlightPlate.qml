import QtQuick
import qs.theme

// A `fillPressed` plate that fades in while `lit` (v2, #98): behind a hovered
// launcher icon (a circle: radius = half the size) and a lit quick-settings
// segment (`radiusQuickSegment`). The owner sizes it and sets `radius`. Fades both
// ways with durFast / easeExit.
Rectangle {
    property bool lit: false

    color: Theme.fillPressed
    opacity: lit ? 1 : 0

    Behavior on opacity {
        NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
    }
}
