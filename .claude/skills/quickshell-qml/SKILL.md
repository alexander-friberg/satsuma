---
name: quickshell-qml
description: How to write, run and debug Satsuma's QML shell on Quickshell. Use whenever creating or changing anything under shell/ (components, modules, services, theme, config).
---

# Quickshell + QML in Satsuma

Quickshell is niche and changes between releases. **Never write a Quickshell type,
property or import from memory.** Look it up for the pinned version first.

## 0. Know the version

- The pinned version is in `docs/dependencies.md`. Check what's installed:
  `qs --version`.
- Docs are versioned: `https://quickshell.org/docs/v<version>/types/<Module>/<Type>`,
  e.g. `.../docs/v0.2.0/types/Quickshell.Io/IpcHandler`. Use the page for the pinned
  version, not "latest".
- If installed and pinned versions differ, stop and tell Alex (decorum: ask, don't
  guess). Log it in the devlog.

## 1. Where code goes (design doc §4.2, §4.3)

| Folder | Holds | May import |
|---|---|---|
| `shell/theme/` | `Theme.qml` singleton, mirrors `docs/design/tokens.md` | `shell/config/` only (for `reducedMotion`, #2) |
| `shell/components/` | Pill, Switch, Card, Slider, ListRow, … (the only things that draw outlines/fills) | Theme |
| `shell/services/` | Data only: Battery, Network, Audio, Notifications, Hyprland state | Quickshell modules |
| `shell/modules/` | Bar, WorkspaceDots, ArcLauncher, cards… | components, services, Theme, config |
| `shell/config/` | User settings: launcher apps, `revealOnEdgeHover`, `reducedMotion` | nothing |

One component per file, file name = type name (PascalCase).

## 2. Theme rules

- Every color, size, font and duration comes from `Theme`. No literals in
  components or modules, not even `0` for a margin that is a token.
- Adding a value: add it to `tokens.md` **first**, then `Theme.qml`, and note it in
  the devlog. Never invent a value that isn't in the design docs; ask.
- `Theme.qml` is a singleton. Check the pinned docs for how Quickshell declares
  singletons and how config files import each other (module import syntax has
  changed between versions).

## 3. Animation pattern

- Durations always through Theme so `reducedMotion` works: Theme exposes durations
  that become 0 when `reducedMotion` is true; components never check the flag
  themselves.
- Appearing/growing/moving into place: `Easing.OutBack` with
  `easing.overshoot: Theme.overshoot` (1.2). Disappearing/shrinking/fading out:
  `Easing.OutCubic`. Never `Easing.Linear`.
- Prefer `Behavior on <prop>` for simple state-driven changes and `Transition` for
  state machines (inactive ↔ active).
- Staggered sequences: delay per item = `index * Theme.stagger`. Check the total
  against `durMax` (350 ms).

## 4. Shell surfaces

- Every top-level surface (bar, overlay, cards, launcher, popups) is a layer-shell
  window with a fixed namespace: `satsuma-bar`, `satsuma-overlay`, `satsuma-card`,
  `satsuma-launcher`, `satsuma-popup` (notification popups, #119). Hyprland layer
  rules target these names (blur etc.), so never rename one without updating `hypr/`
  and the design doc.
- Per-monitor surfaces: full shell on the primary monitor, dots + compact status on
  others (design doc §3.6).
- Workspace and monitor data come from Quickshell's Hyprland module, not from
  polling `hyprctl`.

## 5. IPC for keybinds

Keybinds in `hypr/` reach the shell through an `IpcHandler` (module `Quickshell.Io`):
a `target` name plus functions, called from the terminal as

```sh
qs -p shell/ ipc call <target> <function> [args]
qs -p shell/ ipc show        # list targets and functions
```

Targets: `satsuma` for shell-wide actions (e.g. `toggleOverlay`, `toggleLauncher`).
Keep handler functions thin: they call into a module or service.

## 6. Run, reload, debug

- Run the dev shell: `scripts/run-shell.sh` (in the background). It removes
  `QT_SCALE_FACTOR`, so the shell follows the monitor scale and one design px = one
  logical px (design doc §1.5, #113). IPC and kill still use `qs -p shell/ …`. Quickshell
  reloads when files change. Watch its output for QML errors after every save.
- Alex's real bar (Waybar) may run at the same time during development. Don't kill it.
- Lint every changed file: `scripts/lint.sh <files>` (paths relative to `shell/`;
  no arguments = every file). It runs the Qt 6 `qmllint` (`/usr/lib/qt6/bin/qmllint`;
  `/usr/bin/qmllint` is Qt 5's and proves nothing) with Quickshell's import dir, and
  exits 1 on any warning except the singleton exception (DoD §2.5). New files or a
  fresh clone: if imports of `qs.*` fail or the script says the import dir is
  missing, run `touch shell/.qmlls.ini && env -u QT_SCALE_FACTOR timeout 3 qs -p
  shell/` once. A false positive from Quickshell's type info may be silenced on its
  line (`// qmllint disable <category>`) with a comment saying why (e.g. PanelWindow,
  #18).
- Stop the dev instance when you're done (check `qs --help` for the pinned version's
  kill/list subcommands; don't `pkill` anything else).

## 7. Done with a UI change?

Run the `visual-check` skill before staging for review.
