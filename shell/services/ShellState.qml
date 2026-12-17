pragma Singleton

import QtQuick
import Quickshell
import qs.theme

// Shell-wide UI state (design doc §3.1): whether the active state (overlay) is open.
// No visuals; modules read it and call open / close / toggle (chevron, Esc, empty
// click, IPC `satsuma toggleOverlay`).
Singleton {
    id: root

    // The active state is open (or opening).
    property bool active: false

    // The overlay is on screen: open, or still playing its close animation. The
    // inactive bar hides its clock and arc peek meanwhile, because the overlay's
    // copies stand in for them during the transition.
    readonly property bool overlayUp: root.active || closing.running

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
        if (root.active)
            closing.stop();
        else
            closing.restart();
    }

    // The close transition's length (bar-active.md: every step is durNormal or less).
    Timer {
        id: closing

        interval: Theme.durNormal
    }
}
