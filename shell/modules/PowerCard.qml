pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the power card (cards.md → Power; v2 spec §7, #96): five plain-icon rows,
// Lock · Log out, a separator, Suspend · Reboot · Shut down. Each acts at once on
// click or Enter, with no confirmation (design doc §3.3), and closes the card.
// Keyboard focus starts on Lock and shows as the row's fill.
RowList {
    id: root

    width: Theme.cardWidth - 2 * Theme.cardPadding
    inCard: true
    focus: true
    // The separator goes before Suspend: session actions above, machine below.
    model: Power.actions.map(a => Object.assign({ separatorBefore: a.action === "suspend" }, a))
    currentIndex: 0
    onActivated: i => {
        ShellState.closeCard();
        Power.run(Power.actions[i].action);
    }
}
