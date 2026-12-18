pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.theme

// The one bar (#86): everything along the bottom edge, in both states (design doc
// §3.1, bar-inactive.md, bar-active.md). The bar's own elements change in place when
// the active state opens; nothing is drawn twice:
// - the clock moves to the centre and grows from 15 / 500 to 44 / 300, and the date
//   fades in under it;
// - the arc grows from its peek (chord, rise and place animate, OutBack), and from
//   `arcIconDelay` the launcher icons come in along it;
// - the status battery, bolt and Wi-Fi fade out where they are, the chevron fades
//   out, and the four pills fade in and rise `barSlide` into place (v2 spec §5,
//   #98).
// Only the primary monitor has the peek and the active state (§3.6). The dim and the
// blur are the overlay's (Overlay.qml), a separate layer behind this one.
//
// Opening uses easeEnter over durNormal (≤ durMax), the launcher icons durFast after
// their stagger (ArcLauncher); closing is the reverse with easeExit over `durClose`.
Item {
    id: root

    // This monitor has the peek and the active state.
    required property bool primary
    // A screen-sized item, for card positions in screen coordinates (CardHost).
    required property Item screenSpace

    readonly property bool active: root.primary && ShellState.active

    // Height the inactive bar takes above the screen bottom.
    readonly property real inactiveReach: Math.max(status.reach, root.primary ? arcPeek.reach : 0)

    // The gap between the reserved strip and the window frame, in logical px.
    required property real frameGap

    // The compact status's centre line: halfway between the window frame's bottom
    // edge and the screen bottom (Alex, #123).
    readonly property real compactY: root.height - (Theme.reservedBottom + root.frameGap) / 2
    // The active pills' centre line: the middle of the `statusHeight` row whose
    // bottom is `statusBottom` above the screen bottom (v2 spec §4).
    readonly property real lineY: root.height - Theme.statusBottom - Theme.statusHeight / 2
    readonly property real compactScale: Theme.fontClockSmall / Theme.fontClockLarge

    // The arc peek and the bottom edge strip, for the inactive input mask (Bar).
    readonly property alias peek: arcPeek
    readonly property alias edge: edgeStrip

    state: root.active ? "active" : root.primary && arcPeek.hovered ? "peekHover" : ""
    states: [
        State {
            name: "active"
            PropertyChanges {
                arc.chord: Theme.arcWidth
                arc.rise: Theme.arcHeight
                arc.color: Theme.arcColor
                arc.y: root.height - Theme.arcBottom - Theme.arcHeight - Theme.arcStroke / 2
                clockText.scale: 1
                clockText.x: (root.width - clockText.width) / 2
                clockText.y: root.height - Theme.clockBaselineBottom - clockText.baselineOffset
                dateText.opacity: 1
                battery.opacity: 0
                bar.opacity: 1
                bar.y: root.lineY - bar.height / 2
            }
        },
        // Hovering the peek: the arc grows a little (v2 spec §3).
        State {
            name: "peekHover"
            PropertyChanges {
                arc.chord: Theme.arcPeekHoverChord
                arc.rise: Theme.arcPeekHoverRise
                arc.color: Theme.arcPeekHoverColor
                arc.y: root.height - Theme.arcPeekBaseline - Theme.arcPeekHoverRise - Theme.arcStroke / 2
            }
        }
    ]
    // One Transition per direction: a Behavior with a conditional easing picks the
    // previous direction's curve (see Pill).
    transitions: [
        Transition {
            to: "active"
            NumberAnimation {
                properties: "opacity,x,y,scale,chord,rise"
                duration: Theme.durNormal
                easing.type: Theme.easeEnter
                easing.overshoot: Theme.overshoot
            }
            ColorAnimation { duration: Theme.durNormal; easing.type: Theme.easeExit }
        },
        Transition {
            from: "active"
            NumberAnimation {
                properties: "opacity,x,y,scale,chord,rise"
                duration: Theme.durClose
                easing.type: Theme.easeExit
            }
            ColorAnimation { duration: Theme.durClose; easing.type: Theme.easeExit }
        },
        // The peek's hover: durFast, growing with easeEnter (OutBack), back with
        // easeExit.
        Transition {
            from: ""
            to: "peekHover"
            NumberAnimation {
                properties: "y,chord,rise"
                duration: Theme.durFast
                easing.type: Theme.easeEnter
                easing.overshoot: Theme.overshoot
            }
            ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
        },
        Transition {
            from: "peekHover"
            to: ""
            NumberAnimation {
                properties: "y,chord,rise"
                duration: Theme.durFast
                easing.type: Theme.easeExit
            }
            ColorAnimation { duration: Theme.durFast; easing.type: Theme.easeExit }
        }
    ]

    // Active: empty space closes the open card, else the active state. The bar's own
    // controls take their clicks first.
    MouseArea {
        anchors.fill: parent
        enabled: root.active
        onClicked: ShellState.card !== "" ? ShellState.closeCard() : ShellState.close()
    }

    // Bottom edge strip: hovering it opens the active state (`revealOnEdgeHover`).
    Item {
        id: edgeStrip

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Theme.grid
        enabled: Config.revealOnEdgeHover && root.primary && !root.active

        HoverHandler {
            onHoveredChanged: if (hovered) ShellState.open()
        }
    }

    // Compact status layout: places the battery, the bolt and Wi-Fi. Its clock and
    // battery are slots; the bar draws them (clockText, battery) so they can move.
    CompactStatus {
        id: status

        // The reserved strip's height; the status row lies inside it.
        readonly property real reach: Theme.reservedBottom

        active: root.active
        x: Theme.statusX
        y: root.compactY - status.height / 2
    }

    ArcPeek {
        id: arcPeek

        visible: root.primary
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    // Inactive: the floating peek, its chord `arcPeekBaseline` above the bottom.
    Arc {
        id: arc

        visible: root.primary
        chord: Theme.arcPeekChord
        rise: Theme.arcPeekRise
        color: Theme.arcPeekColor
        x: (root.width - arc.width) / 2
        y: root.height - Theme.arcPeekBaseline - Theme.arcPeekRise - Theme.arcStroke / 2
    }

    ArcLauncher {
        anchors.fill: parent
        visible: root.primary
        centreX: arc.x + arc.width / 2
        // The apex's stroke centre is half a stroke below the arc's top.
        centreY: arc.y + Theme.arcStroke / 2 + arc.radius
        radius: arc.radius
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    // Drawn at the large size and scaled down to the compact clock's size and place
    // when inactive. Scaling is about the centre, so the centre is placed. Active:
    // its baseline `clockBaselineBottom` above the screen bottom. The weight can't
    // animate: medium while inactive, light while active (v2 spec §3–4). The
    // inactive status casts `shadowText`.
    Text {
        id: clockText

        text: Qt.formatTime(clock.date, "HH:mm")
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontClockLarge
        font.weight: root.active ? Theme.fontWeightLight : Theme.fontWeightMedium
        layer.enabled: !root.active
        layer.effect: TextShadow {
            sourceScale: root.compactScale
        }
        scale: root.compactScale
        x: status.x + status.clockSlot.x + status.clockSlot.width / 2 - clockText.width / 2
        y: root.compactY - clockText.height / 2
    }

    // Active: the date under the clock, `ddd d MMM`, its baseline
    // `dateBaselineBottom` above the screen bottom (new in v2).
    Text {
        id: dateText

        visible: root.primary
        opacity: 0
        text: Qt.formatDate(clock.date, "ddd d MMM")
        color: Theme.textSecondary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
        font.weight: Theme.fontWeight
        x: (root.width - dateText.width) / 2
        y: root.height - Theme.dateBaselineBottom - dateText.baselineOffset
    }

    // The status battery: fades out where it is when the active state opens (the
    // battery pill shows the charge there).
    BatteryIcon {
        id: battery

        visible: Battery.present
        width: Theme.batteryBarWidth + Theme.batteryBarNubGap + Theme.batteryBarNubWidth
        height: Theme.batteryBarHeight
        stroke: Theme.batteryBarStroke
        inset: Theme.batteryBarInset
        radius: Theme.batteryBarRadius
        nubWidth: Theme.batteryBarNubWidth
        nubHeight: Theme.batteryBarNubHeight
        nubGap: Theme.batteryBarNubGap
        boltSize: Theme.batteryBarBolt
        level: Battery.level
        low: Battery.low
        charging: Battery.charging
        layer.enabled: !root.active
        layer.effect: TextShadow {}
        x: status.x + status.batterySlot.x
        y: root.compactY - battery.height / 2
    }

    ActiveBar {
        id: bar

        visible: root.primary
        enabled: root.active
        screenSpace: root.screenSpace
        width: root.width
        opacity: 0
        y: root.lineY - bar.height / 2 + Theme.barSlide
    }

    // A card asked for by key (#32): placed on its pill at the bar's resting line,
    // not where the sliding bar is right now.
    function placeRequested(): void {
        const kind = ShellState.requestedCard;
        if (kind === "" || !root.primary || root.height <= 0)
            return;
        ShellState.requestedCard = "";
        const a = bar.anchorOf(kind);
        const p = root.mapToItem(root.screenSpace, a.x, root.lineY - bar.height / 2 + a.y);
        ShellState.openCard(kind, p.x, p.y);
    }

    onHeightChanged: root.placeRequested()

    Connections {
        target: ShellState

        function onRequestedCardChanged(): void {
            root.placeRequested();
        }
    }
}
