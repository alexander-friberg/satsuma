import QtQuick
import qs.theme

// Unread count on a pill (components-extended.md → Badge): 1–9, then "9+", hidden
// at 0. A ring in the colour behind it cuts it out of the host's outline.
//
// Usage: a sibling of the host pill, `Badge { host: mailPill; count: n }`.
Item {
    id: root

    property int count: 0
    // The item it sits on (a sibling): top-right corner, badgeOffsetTop above and
    // badgeOffsetRight outside.
    property Item host: null
    // The colour behind the badge; the owner knows it (design doc §1.2: the ring
    // is a cut-out, not a second outline).
    property color ringColor: Theme.surface

    readonly property bool shown: count > 0
    // Keeps the last count while the badge shrinks away at 0.
    readonly property int shownCount: count > 0 ? count : lastCount
    readonly property string label: shownCount > 9 ? "9+" : shownCount.toString()

    implicitWidth: Math.max(Theme.badgeSize, digits.implicitWidth + 2 * Theme.badgePadding)
    implicitHeight: Theme.badgeSize

    anchors.top: host ? host.top : undefined
    anchors.topMargin: -Theme.badgeOffsetTop
    anchors.right: host ? host.right : undefined
    anchors.rightMargin: -Theme.badgeOffsetRight

    visible: scale > 0
    scale: 0

    // Ring: the disc grown by badgeRing on every side, in the colour behind.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -Theme.badgeRing
        radius: Theme.radiusPill(height)
        color: root.ringColor
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusPill(height)
        color: Theme.switchNeutral

        Text {
            id: digits

            anchors.centerIn: parent
            text: root.label
            color: Theme.surface
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBadge
            font.weight: Theme.fontBadgeWeight
        }
    }

    // Appear: scale 0 → 1 (easeEnter). Hide: → 0 (easeExit).
    states: State {
        name: "shown"
        when: root.shown
        PropertyChanges { root.scale: 1 }
    }
    transitions: [
        Transition {
            to: "shown"
            NumberAnimation { property: "scale"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
        },
        Transition {
            from: "shown"
            NumberAnimation { property: "scale"; duration: Theme.durFast; easing.type: Theme.easeExit }
        }
    ]

    // Count change while shown: 1 → scaleBadgePop (easeEnter) → 1 (easeExit),
    // durFast in total. Plays on the disc and ring together (a child scale, so it
    // doesn't fight the appear / hide transition on root.scale).
    transform: Scale {
        id: pop

        origin.x: root.width / 2
        origin.y: root.height / 2
    }
    SequentialAnimation {
        id: popAnim

        NumberAnimation {
            target: pop
            properties: "xScale,yScale"
            to: Theme.scaleBadgePop
            duration: Theme.durFast / 2
            easing.type: Theme.easeEnter
            easing.overshoot: Theme.overshoot
        }
        NumberAnimation {
            target: pop
            properties: "xScale,yScale"
            to: 1
            duration: Theme.durFast / 2
            easing.type: Theme.easeExit
        }
    }

    // The last count above 0.
    property int lastCount: 0
    onCountChanged: {
        if (lastCount > 0 && count > 0 && count !== lastCount && root.scale > 0)
            popAnim.restart();
        if (count > 0)
            lastCount = count;
    }
}
