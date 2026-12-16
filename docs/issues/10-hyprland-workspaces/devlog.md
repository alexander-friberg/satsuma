# #10 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — reviewer: lint fixed with the _Ipc import

**What happened:** The first review failed Workspaces.qml on DoD §2.5: the public
`import Quickshell.Hyprland` doesn't resolve in qmllint, so the file had import and
unqualified warnings (and lint checked none of its Hyprland usage). An extra
DoD exception is Alex's call, not a routine gap.

**Why / decision:** It now imports `Quickshell.Hyprland._Ipc` (the same types), with
a comment pointing to #34. qmllint: only the singleton exception. The runtime check
on the live session gives the same result: monitors eDP-1, primary eDP-1, dots
`1 2* 3`, `isPrimary` true.

**Follow-up:** #34 (back to the public import)

## 2026-12-16 — implementation and tests

**What happened:** Built `services/Workspaces.qml` and `Config.primaryMonitor`. API
taken from the installed Quickshell 0.3.2 qmltypes (plan.md). Tests in a scratchpad
harness, read-only on Alex's live session (no switching, no test windows, no
headless monitor):
- `entries()` with fake workspaces: monitor A {3 active, empty; 1 with 2 windows; 7
  empty, inactive; 5; −98 special} → `1 3*(empty) 5`; monitor B → `2*`.
- `neighbour()`: +1 → 5, −1 → 1, wraps from the last to the first, −1 for one dot
  or none.
- `primary`: with `primaryMonitor` "nope" → eDP-1 (lowest id); "eDP-1" → eDP-1.
  `isPrimary(eDP-1 screen)` true.
- Live vs `hyprctl`: workspaces 1, 2, 3 occupied, 2 active → `1 2*f 3`. Same.
- Passive logger, 10 min while Alex worked: every workspace switch he made showed up
  immediately (10:57:01–10:57:35: 2 → 1 → 2 → 1 → 2 → 3 → 2 → 1 → 2), without a
  reload. No window opened or closed and no monitor was plugged in during the run,
  so occupied/empty changes are covered by the unit test only. They come from the
  same live model (`toplevels`).
- Quickshell's Hyprland connection starts on first use: right after startup the
  lists are empty for a moment, then fill in (the logger shows it), so modules see
  the data arrive.

**Why / decision:** Agent decisions under Alex's standing instruction (plan.md,
"Open questions"): `primaryMonitor` config with lowest-id fallback; scroll wraps;
the Hyprland import (see the entry above).

qmllint (Qt 6): Config.qml shows only the singleton exception. Workspaces.qml also
shows "Failed to import Quickshell.Hyprland" plus the unqualified-access and
unresolved `HyprlandMonitor` warnings that follow from it. Importing each submodule
(`_Ipc`, `_FocusGrab`, `_GlobalShortcuts`, `_SurfaceExtensions`) on its own lints
clean, and Quickshell.Wayland / Io / UPower / Bluetooth import fine. So this is a
qmllint/Quickshell module-layout problem, not this file's.

**Follow-up:** #34 (lint tooling: the Quickshell.Hyprland import), #19 (workspace
dots use this service)

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
