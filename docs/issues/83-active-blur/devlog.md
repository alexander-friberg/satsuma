# #83 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshots (not committed: Alex's windows) vs bar-active.png.
Before: the dim and blur stopped at the reserved strips (wallpaper sharp above and
below). After: the whole screen is dimmed and blurred, the dots and the shell sharp on
top; the bottom row now sits where bar-active.png has it (it was ≈ 38 px high, the
offset noted in #32's font pass). Power card above its pill, launcher at
`launcherTop`, lock preview full screen.
Tested on Alex's running shell (it reloads from the repo since #32).

## 2026-12-17 — cause and fix

**What happened:** Measured the overlay (`hyprctl layers`: y 38, h 599 of 675) and
traced the layer-shell requests on a scratch copy of the shell (`WAYLAND_DEBUG=1`):
Quickshell 0.3.2 sends exclusive zone 0 for `ExclusionMode.Ignore`, and also for an
explicit `exclusiveZone: -1`. Negative margins work. The first try placed cards 38 px
low (the card window still started below the strip), so every full-screen window got
the margins. qmllint's types lack PanelWindow's `margins` group: inline
`missing-property` exceptions with a comment, like the `uncreatable-type` ones.

**Why / decision:** One source for the strip sizes (derived tokens), used by the bar
and the windows that cover it. #86 (one bar) will rework these surfaces; this keeps
the current ones correct until then.

**Follow-up:** #86

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
