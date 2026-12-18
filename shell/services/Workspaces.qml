pragma Singleton

import QtQuick
import Quickshell
// The public module is `Quickshell.Hyprland`, but Qt 6 qmllint can't resolve it
// (Quickshell 0.3.2); its `_Ipc` submodule holds the same types and lints clean.
// Back to the public import once #34 solves that.
import Quickshell.Hyprland._Ipc
import qs.config

// Workspace and monitor data for the bar (design doc §3.3, §3.6, §4.4). Data only:
// no visuals. Comes from Quickshell's Hyprland integration, which follows
// Hyprland's events, so everything here updates live without polling `hyprctl`.
//
// A workspace entry: { id, name, active, focused, urgent, occupied }, where
// `active` = shown on its monitor, `focused` = the focused monitor's active one.
Singleton {
    id: root

    // The focused monitor's name (the launcher opens there, #31).
    readonly property string focusedName: Hyprland.focusedMonitor?.name ?? ""

    // Hyprland monitors, ordered by Hyprland id.
    readonly property var monitors: Hyprland.monitors.values.slice().sort((a, b) => a.id - b.id)

    // The monitor that gets the full shell: Config.primaryMonitor by name if it is
    // connected, otherwise the lowest id. Null with no monitors.
    readonly property HyprlandMonitor primary: {
        const named = root.monitors.find(m => m.name === Config.primaryMonitor);
        return named ?? root.monitors[0] ?? null;
    }

    // The dots for a monitor (by name): occupied workspaces plus the active one,
    // sorted by id. Special workspaces (negative ids, scratchpads) are left out.
    function on(monitorName: string): var {
        return root.entries(Hyprland.workspaces.values, monitorName);
    }

    // Pure part of on(), so it can be tested with plain objects: anything with
    // id, name, active, focused, urgent, monitor.name and toplevels.values.
    function entries(workspaces: var, monitorName: string): var {
        return workspaces
            .filter(w => w.id > 0 && w.monitor && w.monitor.name === monitorName)
            .map(w => ({
                id: w.id,
                name: w.name,
                active: w.active,
                focused: w.focused,
                urgent: w.urgent,
                occupied: w.toplevels.values.length > 0
            }))
            .filter(e => e.occupied || e.active)
            .sort((a, b) => a.id - b.id);
    }

    // Is this Quickshell screen the primary monitor? For per-screen Variants.
    function isPrimary(screen: ShellScreen): bool {
        const m = Hyprland.monitorFor(screen);
        return m !== null && root.primary !== null && m.name === root.primary.name;
    }

    // The Hyprland scale of this Quickshell screen's monitor; 1 until it is known.
    function scaleOf(screen: ShellScreen): real {
        return Hyprland.monitorFor(screen)?.scale || 1;
    }

    // The workspace id `delta` steps from the monitor's active one among its dots,
    // wrapping around (scroll to cycle, §3.3). -1 when there is nothing to move to.
    function neighbour(list: var, delta: int): int {
        if (list.length < 2)
            return -1;
        const at = Math.max(0, list.findIndex(e => e.active));
        const n = list.length;
        return list[((at + delta) % n + n) % n].id;
    }

    // Switch the monitor showing it to workspace `id` (a dot click).
    function switchTo(id: int): void {
        const w = Hyprland.workspaces.values.find(w => w.id === id);
        if (w)
            w.activate();
    }

    // Scroll on the dots: the next / previous dot on that monitor.
    function next(monitorName: string): void {
        root.switchTo(root.neighbour(root.on(monitorName), 1));
    }

    function previous(monitorName: string): void {
        root.switchTo(root.neighbour(root.on(monitorName), -1));
    }
}
