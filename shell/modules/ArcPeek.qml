import QtQuick
import qs.components
import qs.theme

// Inactive state, bottom center (bar-inactive.md → Pull-up hint): the top of the
// launcher arc above the screen edge (`arcPeekWidth` visible) and the chevron
// `chevronArcGap` above its apex. Primary monitor only. Opening the active state is
// a later issue; nothing reacts to clicks yet.
Item {
    id: root

    // Height above the screen bottom that the peek and chevron take.
    readonly property real reach: root.apexRise + Theme.chevronArcGap + Theme.chevronHeight

    // Apex (outer edge of the stroke) above the screen bottom.
    readonly property real apexRise: arc.riseAt(Theme.arcPeekWidth) + Theme.stroke / 2

    implicitWidth: Theme.arcWidth
    implicitHeight: root.reach

    Arc {
        id: arc

        anchors.horizontalCenter: parent.horizontalCenter
        // The arc's top is its apex's outer edge; the rest runs below the screen.
        y: root.height - root.apexRise
    }

    Chevron {
        anchors.horizontalCenter: parent.horizontalCenter
        y: arc.y - Theme.chevronArcGap - Theme.chevronHeight
        direction: "up"
        onScrim: true
    }
}
