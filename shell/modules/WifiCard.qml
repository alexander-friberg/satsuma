pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the Wi-Fi card (cards.md → Wi-Fi; v2 spec §7, #96); the master toggle is
// in the title row (CardHost). Networks as chip rows, the glyph by strength:
// `KNOWN NETWORK` over the connected one (green chip), `OTHER NETWORKS` over the
// rest (just `NETWORKS` when none is connected; agent decision #96). Status
// "connecting…" or "saved"; a lock on every secured network. A click connects to a saved
// or open network; on one that needs a password the row opens a password field under
// it (#70): Enter joins ("connecting…"), a failure clears the field and says why in
// its placeholder, Esc or a second click closes it. Scans while the card is open. More than `cardRowsVisible` networks:
// the list scrolls. Radio off, or nothing in range: the empty state, as in the
// notification card.
Item {
    id: root

    // The network whose password field is open ("" = none).
    property string asking: ""

    // Row model for the list (pure, for tests).
    function rowsOf(nets: var, joining: string): var {
        // Connected first (Wifi.networks is sorted so): the first unconnected row
        // starts the second group.
        const anyConnected = nets.length > 0 && nets[0].connected;
        return nets.map((n, i) => ({
            icon: Wifi.strengthGlyph(n.strength),
            chip: true,
            active: n.connected,
            label: n.name,
            status: n.connected ? "" : n.name === joining ? "connecting…" : n.known ? "saved" : "",
            trailingIcon: n.secured ? "lock" : "",
            header: n.connected ? (i === 0 ? "Known network" : "")
                : i === (anyConnected ? 1 : 0) ? (anyConnected ? "Other networks" : "Networks") : ""
        }));
    }

    readonly property bool listed: Wifi.enabled && Wifi.networks.length > 0

    width: Theme.cardWidth - 2 * Theme.cardPadding
    height: root.listed ? scroller.height : emptyState.height

    Component.onCompleted: Wifi.setScanning(true)
    Component.onDestruction: Wifi.setScanning(false)

    // Joined: the field closes.
    Connections {
        target: Wifi
        function onCurrentChanged(): void {
            if (Wifi.current && Wifi.current.name === root.asking)
                root.asking = "";
        }
    }

    function activate(index: int): void {
        const n = Wifi.networks[index];
        if (Wifi.connectTo(n.name))
            root.asking = "";
        else if (n.secured && !n.known) {
            root.asking = root.asking === n.name ? "" : n.name;
            Qt.callLater(root.showField);
        }
    }

    // Scroll so the open field is in view (it may open under the last visible row).
    function showField(): void {
        const i = list.expandedIndex;
        if (i < 0)
            return;
        const bottom = list.bottomOf(i) + Theme.rowSpacing + Theme.searchHeight;
        if (bottom > scroller.contentY + scroller.height)
            scroller.contentY = bottom - scroller.height;
    }

    Flickable {
        id: scroller

        // The rows' fills draw `bleed` past the body on each side (to rowCardInset),
        // so the clip area is that much wider.
        x: -list.bleed
        visible: root.listed
        width: parent.width + 2 * list.bleed
        // About `cardRowsVisible` rows (with their labels), then scroll.
        height: Math.min(list.height, list.bottomOf(Theme.cardRowsVisible - 1))
        contentHeight: list.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        RowList {
            id: list

            x: list.bleed
            width: root.width
            inCard: true
            model: root.rowsOf(Wifi.networks, Wifi.joining)
            currentIndex: Wifi.networks.findIndex(n => n.connected)
            expandedIndex: Wifi.networks.findIndex(n => n.name === root.asking)
            expansion: passwordField
            onActivated: i => root.activate(i)
        }
    }

    // The password field under the asking row (a SearchField with `inCard`: radius
    // `radiusRow`, `lock` glyph, dots). Focused when it opens.
    Component {
        id: passwordField

        SearchField {
            id: field

            icon: "lock"
            password: true
            inCard: true
            placeholder: Wifi.joinFailed === root.asking ? Wifi.joinFailure : "Password"
            onAccepted: Wifi.connectWithPassword(root.asking, field.text)
            onCancelled: root.asking = ""

            // A failed attempt: clear the field for the next try.
            Connections {
                target: Wifi
                function onJoinFailedChanged(): void {
                    if (Wifi.joinFailed === root.asking)
                        field.text = "";
                }
            }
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
            color: Theme.textTertiary
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: !Wifi.available ? "No Wi-Fi device" : Wifi.enabled ? "No networks found" : "Wi-Fi is off"
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
            font.weight: Theme.fontWeight
        }
    }
}
