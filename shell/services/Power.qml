pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Session actions for the power card (cards.md → Power): lock, log out, suspend,
// reboot, shut down. Data only. Each runs its command from Config at once, detached.
//
// Testing: with SATSUMA_POWER_DRY_RUN=1 in the shell's environment, an action only
// logs the command it would run (issue #29: never reboot a live session to test).
Singleton {
    id: root

    // The five actions in card order: { action, label, icon }.
    readonly property var actions: [
        { action: "lock", label: "Lock", icon: "lock" },
        { action: "logout", label: "Log out", icon: "log-out" },
        { action: "suspend", label: "Suspend", icon: "moon" },
        { action: "reboot", label: "Reboot", icon: "rotate-cw" },
        { action: "shutdown", label: "Shut down", icon: "power" }
    ]

    readonly property bool dryRun: Quickshell.env("SATSUMA_POWER_DRY_RUN") === "1"

    // The command for an action, or [] (pure, for tests).
    function commandOf(action: string): var {
        return action === "lock" ? Config.lockCommand
             : action === "logout" ? Config.logoutCommand
             : action === "suspend" ? Config.suspendCommand
             : action === "reboot" ? Config.rebootCommand
             : action === "shutdown" ? Config.shutdownCommand
             : [];
    }

    function run(action: string): void {
        const cmd = root.commandOf(action);
        if (cmd.length === 0)
            return;
        console.info("satsuma power:", action, "→", cmd.join(" "), root.dryRun ? "(dry run)" : "");
        if (!root.dryRun)
            Quickshell.execDetached(cmd);
    }
}
