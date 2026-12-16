# #19 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — implementation and tests

**What happened:** Built `modules/WorkspaceDots.qml` and the `satsuma-dots` surface
in `modules/Bar.qml`. qmllint flagged an id `top` shadowing the window's `top`
anchor property: renamed to `dotsBar`. Clean apart from the PanelWindow line
disables (#18).
Tests on a preview layer (fake entries, logical px on eDP-1, 1200 wide):
- start 1*,2,3: row 226, centered at x 487 (= (1200 − 226) / 2).
- add 5: 1*,2,3,5; row 320; after 360 ms centered at 440.
- remove 2: marked leaving (1*,2-,3,5), after 240 ms gone (1*,3,5), row 226,
  back at 487 by 600 ms.
- active → 5: 1,3,5*. Empty list: no dots, row 0. Then 1*,2,3,4 for the screenshot.
- Live: eDP-1 dots 1, 2, 9* while on the empty workspace 9 = `hyprctl workspaces`
  (1 and 2 have a window).
Click and scroll call `Workspaces.switchTo` / `next` / `previous`, tested in #10;
not clicked here (it would switch Alex's workspace).

**Why / decision:** Agent decisions in plan.md "Open questions".

**Follow-up:** none

## 2026-12-16 — review FAIL, fixed
Reviewer: (1) removing a dot ran shrink (150) then re-center (250) one after the
other = 400 ms, over `durMax`; (2) the dot drew its fill in a module (§4.3.2).
Fix: (1) a leaving dot no longer counts for the layout: each dot has a `slot`
among the staying dots and `rowWidth` uses the staying count, so the shrink and the
re-centering start together (≤ `durNormal`). Re-test: remove 2 → row 226 at once,
centered at 487 by the next sample (+360 ms, timer steps of 120 ms); the dot gone. (2) New
`components/Dot.qml` (circle, `dotActive` / `dotInactive`); WorkspaceDots keeps
model, layout, motion and input.

## 2026-12-16 — visual check
Compared: `screenshots/dots-default.png` (preview layer on `scrim`, workspace 9) vs
bar-inactive.png (top center).
Matches (logical px): dots 38, pitch 94, top 24, row centered; first dot
`dotActive`, the others `dotInactive`; four dots as in the mockup.
Differences: none. The live surface sits under noctalia's own top bar on this
machine (both on the Top layer); expected until Alex switches shells.

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
