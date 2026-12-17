pragma Singleton

import QtQuick
import Quickshell
import qs.theme

// Shell-wide UI state (design doc §3.1, §3.4): whether the active state (overlay) is
// open, and which card is open. No visuals; modules read it and call open / close /
// toggle (chevron, Esc, empty click, IPC `satsuma toggleOverlay`) and openCard /
// closeCard (right-click on a quick-settings icon, Esc, empty click).
Singleton {
    id: root

    // The active state is open (or opening).
    property bool active: false

    // The overlay is on screen: open, or still playing its close animation. The
    // inactive bar hides its clock and arc peek meanwhile, because the overlay's
    // copies stand in for them during the transition.
    readonly property bool overlayUp: root.active || closing.running

    // The open card's kind ("" = none; one card at a time, cards.md) and where it
    // sits: horizontally centred on `cardCentreX`, its bottom at `cardBottom`, both in
    // the primary screen's coordinates (the card host clamps it to `marginX`).
    property string card: ""
    property real cardCentreX: 0
    property real cardBottom: 0

    // Open `kind` above an opener whose centre is `centreX` and whose top is `top`.
    // Opening another card replaces the current one (the host plays exit, then enter).
    function openCard(kind: string, centreX: real, top: real): void {
        root.cardCentreX = centreX;
        root.cardBottom = top - Theme.cardOffset;
        root.card = kind;
    }

    function closeCard(): void {
        root.card = "";
    }

    // A card asked for by kind, without an opener (keybinds, #32). The overlay opens
    // and places it on its pill, then clears this.
    property string requestedCard: ""

    function toggleCard(kind: string): void {
        if (root.active && root.card === kind) {
            root.closeCard();
            return;
        }
        root.open();
        root.requestedCard = ""; // a request never placed can be repeated
        root.requestedCard = kind;
    }

    // The app launcher (design doc §3.5) is open, on the monitor named
    // `launcherScreen`: the caller passes the focused one (Workspaces.focusedName;
    // a service here can't read another singleton of its own folder, see #20).
    property bool launcherOpen: false
    property string launcherScreen: ""

    function toggleLauncher(screenName: string): void {
        if (!root.launcherOpen)
            root.launcherScreen = screenName;
        root.launcherOpen = !root.launcherOpen;
    }

    function closeLauncher(): void {
        root.launcherOpen = false;
    }

    // The session is locked (#76): the lock screen holds every monitor until the
    // password is accepted. Only lock() sets it; the lock screen clears it.
    property bool locked: false
    // Dev aid: the lock screen's look in an ordinary window, nothing locked.
    property bool lockPreview: false

    function lock(): void {
        root.locked = true;
    }

    function open(): void {
        root.active = true;
    }

    function close(): void {
        root.active = false;
    }

    function toggle(): void {
        root.active = !root.active;
    }

    onActiveChanged: {
        if (root.active) {
            closing.stop();
        } else {
            root.closeCard();
            closing.restart();
        }
    }

    // The close transition's length (bar-active.md: every step is durNormal or less).
    Timer {
        id: closing

        interval: Theme.durNormal
    }
}
