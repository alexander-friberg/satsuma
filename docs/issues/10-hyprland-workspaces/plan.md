# #10 — feat(services): Hyprland workspaces and monitors

Issue: https://github.com/alexander-friberg/satsuma/issues/10
Branch: `feat/10-hyprland-workspaces`

## Goal

`shell/services/Workspaces.qml`: a data-only singleton giving, per monitor, the
workspace dots (occupied + active, sorted), the primary monitor, and switch / next /
previous actions, all live from Quickshell's Hyprland integration.

## References

- Design doc sections: §3.1 (top: workspace dots), §3.3 (dots: click to switch,
  scroll to cycle, every monitor), §3.6 (primary monitor gets the full shell), §4.3.3
  (services have no visuals), §4.3.4 (config), §4.4 (Quickshell's Hyprland
  integration, no `hyprctl` polling)
- Mockup files: none (data only; the dots are #19)
- Tokens used: none
- Mockups to compare (for `visual-check`): none

## API checked against the installed Quickshell 0.3.2

From `/usr/lib/qt6/qml/Quickshell/Hyprland/_Ipc/quickshell-hyprland-ipc.qmltypes`:
`Hyprland.monitors` / `.workspaces` (object models, `.values`), `monitorFor(screen)`;
`HyprlandMonitor` `id`, `name`, `activeWorkspace`, `focused`; `HyprlandWorkspace`
`id`, `name`, `active`, `focused`, `urgent`, `monitor`, `toplevels`, `activate()`.
`activate()` switches without a raw dispatch string, which matters with the Lua
config (`Hyprland.usingLua`).

## Approach

1. `shell/config/Config.qml`: `primaryMonitor` (Hyprland name, empty = the monitor
   with the lowest id).
2. `shell/services/Workspaces.qml` (singleton, imports Quickshell's Hyprland types
   and Config only):
   - `monitors`: sorted by id. `primary`: `Config.primaryMonitor` if connected,
     else the lowest id.
   - `on(monitorName)`: entries `{ id, name, active, focused, urgent, occupied }`
     for that monitor's workspaces with id > 0 (no special workspaces), occupied
     (≥ 1 window) or active, sorted by id. The filtering lives in a pure
     `entries(workspaces, monitorName)` so it can be tested with plain objects.
   - `isPrimary(screen)` for per-screen `Variants` in the bar.
   - `neighbour(list, delta)`: the dot `delta` steps from the active one, wrapping
     (scroll cycles); −1 with fewer than 2 dots.
   - `switchTo(id)`, `next(monitorName)`, `previous(monitorName)` via
     `HyprlandWorkspace.activate()`.
   Bindings that call `on()` re-evaluate when any workspace, window or monitor
   property they read changes, so modules update live.
3. Tests (scratchpad harness, read-only on Alex's session): `entries` and
   `neighbour` with fake workspaces; live data vs `hyprctl`; `primary` with and
   without `primaryMonitor`; a passive 10-minute logger of every change while Alex
   works.

## New dependencies

None.

## Edge cases to test

- Empty active workspace (shown as a dot, not occupied); inactive empty workspaces
  (hidden); special workspaces (hidden).
- One dot: next / previous do nothing. Wrapping at both ends.
- `primaryMonitor` names a monitor that isn't connected → lowest id.
- Second monitor connected / disconnected: not done live (it would change Alex's
  session). Monitors come from the same live model, and the logger shows the model
  updating.
- Monitor scale ≠ 1: N/A (no visuals).

## Open questions

None blocking. Agent decisions (Alex's standing instruction, 2026-12-16):
1. The primary monitor is a config setting, `primaryMonitor`; empty means the
   lowest Hyprland id (eDP-1 here). The design doc doesn't say how to pick one.
2. Scrolling wraps around at both ends.
3. qmllint can't resolve `import Quickshell.Hyprland` (Quickshell 0.3.2 with Qt 6.12
   qmllint), although each submodule it imports lints on its own. The file imports
   the `Quickshell.Hyprland._Ipc` submodule, which holds the same types: it lints
   with only the singleton exception and runs the same. A comment points to #34,
   which brings back the public import once the tooling resolves it. (First
   version kept the public import; the reviewer failed it on DoD §2.5.)
