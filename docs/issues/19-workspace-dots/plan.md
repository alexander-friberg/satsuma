# #19 — feat(bar): workspace dots

Issue: https://github.com/alexander-friberg/satsuma/issues/19
Branch: `feat/19-workspace-dots`

## Goal

Dots for occupied + active workspaces at the top of every monitor, each monitor
with its own; click to switch, scroll to cycle; dots scale in / out and the row
re-centers.

## References

- Design doc sections: §3.1 (top: dots in both states), §3.6 (every monitor), §1.3
  (motion), §4.3.3 (layer namespaces)
- Mockup files: `bar-inactive.md` → Workspace dots
- Tokens used: `dotSize` 38, `dotPitch` 94, `marginTop` 24, `dotActive`,
  `dotInactive`, `durFast`, `durNormal`, `easeEnter`, `easeExit`, `overshoot`. No new tokens.
- Mockups to compare (for `visual-check`): `bar-inactive.png` (top center)

## Approach

0. `shell/components/Dot.qml`: the dot (circle, `dotSize`, `dotActive` /
   `dotInactive`), so the module draws no fills itself (§4.3.2).
1. `shell/modules/WorkspaceDots.qml`: `entries` (default
   `Workspaces.on(monitorName)`, from #10) kept in step with a ListModel by
   workspace id, so a disappearing dot can shrink (`durFast`, `easeExit`) before its
   row is removed; a leaving dot stops counting for the layout at once, so shrink and
   re-centering run together. New dots scale in (`durFast`, `easeEnter`). Positions
   `slot × dotPitch` (slot = index among staying dots), and the row centered; both slide (`durNormal`, `easeEnter`) when the row changes.
   Click → `Workspaces.switchTo(id)`; wheel → `next` / `previous`, one step per
   notch (120 units, as in Slider).
2. `shell/modules/Bar.qml`: per monitor a second surface, `satsuma-dots`, anchored
   top/left/right, height `marginTop + dotSize`, no exclusive zone, input mask =
   the dot row only.

## New dependencies

None.

## Edge cases to test

- Dot added / removed in the middle, active changes, empty list.
- Each monitor its own (only one monitor here: `monitorName` per surface).
- `reducedMotion`: durations 0; the removal still completes (ScriptAction).

## Open questions

None blocking. Agent decisions (Alex's standing instruction, 2026-12-16):
1. The dots get their own layer, `satsuma-dots` (design doc §4.3: fixed `satsuma-*`
   namespaces), rather than a full-screen surface.
2. Re-centering and the dots' slide use `easeEnter` (like the RowList highlight).
   The active color switches without a fade (the doc names no animation for it).
3. Scroll down = next workspace, up = previous.
