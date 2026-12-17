pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the Bluetooth card (cards.md → Bluetooth); the master switch is in the
// title row (CardHost). Paired and connected devices as list rows: a glyph for the
// kind, "connected" (the first one selected) or "paired". A click connects or
// disconnects. More than `cardRowsVisible`: the list scrolls. Bluetooth off, no
// adapter, or nothing paired: the empty state, as in the Wi-Fi card.
Item {
    id: root

    // Row model for the list (pure, for tests).
    function rowsOf(devs: var): var {
        return devs.map(d => ({
            icon: BluetoothState.glyphOf(d.kind),
            label: d.name,
            status: d.connected ? "connected" : "paired"
        }));
    }

    readonly property bool listed: BluetoothState.enabled && BluetoothState.devices.length > 0

    width: Theme.cardWidth - 2 * Theme.cardPadding
    height: root.listed ? scroller.height : emptyState.height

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
            model: root.rowsOf(BluetoothState.devices)
            currentIndex: BluetoothState.devices.findIndex(d => d.connected)
            onActivated: i => BluetoothState.toggle(BluetoothState.devices[i].address)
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
            name: BluetoothState.enabled ? "bluetooth" : "bluetooth-off"
            size: Theme.iconEmpty
            color: Theme.outline
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: !BluetoothState.available ? "No Bluetooth adapter" : BluetoothState.enabled ? "No paired devices" : "Bluetooth is off"
            color: Theme.textMuted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontLabel
            font.weight: Theme.fontWeight
        }
    }
}
