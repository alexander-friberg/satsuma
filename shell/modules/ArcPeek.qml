import QtQuick
import qs.components
import qs.services
import qs.theme

// Inactive state, bottom center (bar-inactive.md → Pull-up hint): the top of the
// launcher arc above the screen edge (`arcPeekWidth` visible) and the chevron
// `chevronArcGap` above its apex. Primary monitor only. A click on the chevron or
// the peek opens the active state (#20), and the chevron fades out (durFast,
// easeExit). The bar (BarScene) draws the arc itself, which rises when active (#86);
// the arc here only gives the peek its shape and click area.
Item {
    id: root

    // Height above the screen bottom that the peek and chevron take.
    readonly property real reach: root.apexRise + Theme.chevronArcGap + Theme.chevronHeight

    // Apex (outer edge of the stroke) above the screen bottom.
    readonly property real apexRise: arc.riseAt(Theme.arcPeekWidth) + Theme.stroke / 2

    implicitWidth: Theme.arcWidth
    implicitHeight: root.reach

    // Geometry only: not drawn.
    Arc {
        id: arc

        visible: false
        anchors.horizontalCenter: parent.horizontalCenter
        // The arc's top is its apex's outer edge; the rest runs below the screen.
        y: root.height - root.apexRise
    }

    Chevron {
        id: chevron

        anchors.horizontalCenter: parent.horizontalCenter
        y: arc.y - Theme.chevronArcGap - Theme.chevronHeight
        direction: "up"
        onScrim: true
        onClicked: ShellState.open()
    }

    MouseArea {
        anchors.left: arc.left
        anchors.right: arc.right
        anchors.top: arc.top
        anchors.bottom: parent.bottom
        onClicked: ShellState.open()
    }

    states: State {
        name: "away"
        when: ShellState.active
        PropertyChanges { chevron.opacity: 0 }
    }
    transitions: [
        Transition {
            to: "away"
            NumberAnimation { property: "opacity"; duration: Theme.durFast; easing.type: Theme.easeExit }
        },
        Transition {
            from: "away"
            NumberAnimation { property: "opacity"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
        }
    ]
}
