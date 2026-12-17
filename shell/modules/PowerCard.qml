pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the power card (cards.md → Power): five list rows, Lock · Log out ·
// Suspend · Reboot · Shut down. Each acts at once on click or Enter, with no
// confirmation (design doc §3.3), and closes the card. Keyboard focus starts on Lock.
RowList {
    id: root

    width: Theme.cardWidth - 2 * Theme.cardPadding
    inCard: true
    focus: true
    model: Power.actions
    currentIndex: 0
    onActivated: i => {
        ShellState.closeCard();
        Power.run(Power.actions[i].action);
    }
}
