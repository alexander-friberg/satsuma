import QtQuick
import qs.components
import qs.services
import qs.theme

// Inactive state, bottom centre (v2 spec §3, #97): the hover and click area of the
// arc peek (`arcPeekHitWidth` × `arcPeekHitHeight`, on the screen edge) and the
// chevron `chevronArcGap` above the resting peek's apex. The bar (BarScene) draws
// the arc itself: it floats with its chord `arcPeekBaseline` above the edge, grows
// while this area is hovered, and grows into the active arc (#86). Hovering lifts
// the chevron `chevronHoverLift`, as far as the apex rises. A click opens the active
// state, and the chevron fades out (durFast, easeExit). Primary monitor only.
Item {
    id: root

    readonly property bool hovered: hover.hovered

    // Apex (outer edge of the stroke) of the resting peek, above the screen bottom.
    readonly property real apexRise: Theme.arcPeekBaseline + Theme.arcPeekRise + Theme.arcStroke / 2
    // Height above the screen bottom the peek takes (the hit area is the tallest).
    readonly property real reach: Math.max(Theme.arcPeekHitHeight, root.apexRise + Theme.chevronArcGap + Theme.chevronHeight)

    implicitWidth: Theme.arcPeekHitWidth
    implicitHeight: root.reach

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: ShellState.open()
    }

    Chevron {
        id: chevron

        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - root.apexRise - Theme.chevronArcGap - Theme.chevronHeight
        direction: "up"
        color: Theme.chevronColor
        strokeWidth: Theme.chevronStroke
        lifted: root.hovered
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
