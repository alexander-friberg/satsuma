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
// - the clock grows from the compact clock into the large clock under the arc;
// - the battery (the same glyph in both states, #84) moves from the compact status
//   to the bottom row's left end;
// - the arc rises from its peek, and the launcher icons rise out of it;
// - the bolt and Wi-Fi fade out, the chevron fades out, and the mail, quick-settings
//   and power pills fade and slide up into place.
// Only the primary monitor has the peek and the active state (§3.6). The dim and the
// blur are the overlay's (Overlay.qml), a separate layer behind this one.
//
// Opening uses easeEnter, closing easeExit; every step takes durNormal (≤ durMax),
// the launcher icons durFast after their stagger (ArcLauncher).
Item {
    id: root

    // This monitor has the peek and the active state.
    required property bool primary
    // A screen-sized item, for card positions in screen coordinates (CardHost).
    required property Item screenSpace

    readonly property bool active: root.primary && ShellState.active

    // Height the inactive bar takes above the screen bottom.
    readonly property real inactiveReach: Math.max(status.reach, root.primary ? arcPeek.reach : 0)

    // Bottom row centre line (bar-active.md: everything `marginBottom` above the
    // screen bottom, centred on one line).
    readonly property real lineY: root.height - Theme.marginBottom - Theme.pillHeight / 2
    // The compact status's centre line (centred on the small battery, `statusBottom`
    // above the screen bottom).
    readonly property real compactY: root.height - Theme.statusBottom - Theme.batterySmallHeight / 2
    readonly property real compactScale: Theme.fontClockSmall / Theme.fontClockLarge

    // The arc peek and the bottom edge strip, for the inactive input mask (Bar).
    readonly property alias peek: arcPeek
    readonly property alias edge: edgeStrip

    state: root.active ? "active" : ""
    states: State {
        name: "active"
        PropertyChanges {
            arc.y: root.height - Theme.arcBottom - Theme.arcHeight - Theme.stroke / 2
            clockText.scale: 1
            clockText.x: (root.width - clockText.width) / 2
            clockText.y: root.lineY - clockText.height / 2
            battery.x: Theme.marginX
            battery.y: root.lineY - battery.height / 2
            bar.opacity: 1
            bar.y: root.lineY - bar.height / 2
        }
    }
    // One Transition per direction: a Behavior with a conditional easing picks the
    // previous direction's curve (see Pill).
    transitions: [
        Transition {
            to: "active"
            NumberAnimation {
                properties: "opacity,x,y,scale"
                duration: Theme.durNormal
                easing.type: Theme.easeEnter
                easing.overshoot: Theme.overshoot
            }
        },
        Transition {
            from: "active"
            NumberAnimation {
                properties: "opacity,x,y,scale"
                duration: Theme.durNormal
                easing.type: Theme.easeExit
            }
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

        // Top of the status above the screen bottom.
        readonly property real reach: Theme.statusBottom + Theme.batterySmallHeight / 2 + status.height / 2

        active: root.active
        x: Theme.marginX
        y: root.compactY - status.height / 2
    }

    ArcPeek {
        id: arcPeek

        visible: root.primary
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    Arc {
        id: arc

        visible: root.primary
        x: (root.width - arc.width) / 2
        // Inactive: the peek (its apex's outer edge peek.apexRise above the bottom).
        y: root.height - arcPeek.apexRise
    }

    ArcLauncher {
        anchors.fill: parent
        visible: root.primary
        centreX: arc.x + arc.width / 2
        // The apex's stroke centre is half a stroke below the arc's top.
        centreY: arc.y + Theme.stroke / 2 + arc.radius
        radius: arc.radius
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    // Drawn at the large size and scaled down to the compact clock's size and place
    // when inactive. Scaling is about the centre, so the centre is placed.
    Text {
        id: clockText

        text: Qt.formatTime(clock.date, "HH:mm")
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontClockLarge
        font.weight: Theme.fontWeight
        scale: root.compactScale
        x: status.x + status.clockSlot.x + status.clockSlot.width / 2 - clockText.width / 2
        y: root.compactY - clockText.height / 2
    }

    BatteryGlyph {
        id: battery

        visible: Battery.present
        level: Battery.level
        low: Battery.low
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
