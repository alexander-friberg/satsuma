pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the Wi-Fi card (cards.md → Wi-Fi); the master switch is in the title row
// (CardHost). Networks as list rows: glyph by strength, "connected" (selected) or
// "saved", a lock on secured networks that aren't saved. A click connects to a saved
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
        return nets.map(n => ({
            icon: Wifi.strengthGlyph(n.strength),
            label: n.name,
            status: n.connected ? "connected" : n.name === joining ? "connecting…" : n.known ? "saved" : "",
            trailingIcon: n.secured && !n.known ? "lock" : ""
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
        const bottom = (i + 1) * list.pitch + Theme.searchHeight;
        if (bottom > scroller.contentY + scroller.height)
            scroller.contentY = bottom - scroller.height;
    }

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
            model: root.rowsOf(Wifi.networks, Wifi.joining)
            currentIndex: Wifi.networks.findIndex(n => n.connected)
            expandedIndex: Wifi.networks.findIndex(n => n.name === root.asking)
            expansion: passwordField
            onActivated: i => root.activate(i)
        }
    }

    // The password field under the asking row (a SearchField with `inCard`: the card-radius outline,
    // `lock` glyph, dots). Focused when it opens.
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
