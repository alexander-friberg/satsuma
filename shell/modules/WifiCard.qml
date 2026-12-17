pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the Wi-Fi card (cards.md → Wi-Fi); the master switch is in the title row
// (CardHost). Networks as list rows: glyph by strength, "connected" (selected) or
// "saved", a lock on secured networks that aren't saved. A click connects to a saved
// or open network; one that needs a password does nothing for now (no password
// entry yet). Scans while the card is open. More than `cardRowsVisible` networks:
// the list scrolls. Radio off, or nothing in range: the empty state, as in the
// notification card.
Item {
    id: root

    // Row model for the list (pure, for tests).
    function rowsOf(nets: var): var {
        return nets.map(n => ({
            icon: Wifi.strengthGlyph(n.strength),
            label: n.name,
            status: n.connected ? "connected" : n.known ? "saved" : "",
            trailingIcon: n.secured && !n.known ? "lock" : ""
        }));
    }

    readonly property bool listed: Wifi.enabled && Wifi.networks.length > 0

    width: Theme.cardWidth - 2 * Theme.cardPadding
    height: root.listed ? scroller.height : emptyState.height

    Component.onCompleted: Wifi.setScanning(true)
    Component.onDestruction: Wifi.setScanning(false)

    Flickable {
        id: scroller

        // The rows' outlines draw `bleed` past the body on each side (to rowCardInset),
        // so the clip area is that much wider.
        x: -list.bleed
        visible: root.listed
        width: parent.width + 2 * list.bleed
        height: Math.min(list.height, Theme.cardRowsVisible * list.pitch - Theme.rowSpacing)
        contentHeight: list.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        RowList {
            id: list

            x: list.bleed
            width: root.width
            inCard: true
            model: root.rowsOf(Wifi.networks)
            currentIndex: Wifi.networks.findIndex(n => n.connected)
            onActivated: i => Wifi.connectTo(Wifi.networks[i].name)
        }
    }

    Column {
        id: emptyState

        visible: !root.listed
        width: parent.width
        topPadding: Theme.emptyStatePadding
        bottomPadding: Theme.emptyStatePadding
        spacing: Theme.emptyStateGap

        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: Wifi.enabled ? "wifi-zero" : "wifi-off"
            size: Theme.iconEmpty
            color: Theme.outline
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: !Wifi.available ? "No Wi-Fi device" : Wifi.enabled ? "No networks found" : "Wi-Fi is off"
            color: Theme.textMuted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontLabel
            font.weight: Theme.fontWeight
        }
    }
}
