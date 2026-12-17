# #109 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — reload and visual check wait for Alex

**What happened:** `luac -p hypr/satsuma.lua` passes. The agent's shell can't connect
to the Hyprland socket (`hyprctl` fails with "Couldn't connect … (4)" though
`HYPRLAND_INSTANCE_SIGNATURE` is set; the sandbox blocks the socket), so
`hyprctl reload`, `configerrors`, `getoption decoration:rounding`, `hyprctl binds` and
a `grim` capture of a window corner couldn't run here.

**Why / decision:** The hyprland-lua skill needs Alex's OK for `hyprctl reload`
anyway, so the agent doesn't go around the sandbox. Alex may already run these values
(the hand edit sat in the repo file Hyprland loads; not verified). Once this merges, Alex runs
`hyprctl reload && hyprctl configerrors && hyprctl getoption decoration:rounding`,
then tries SUPER+Tab and SUPER+T. The PR lists these steps.
Visual check: no mockup to compare (v2 doesn't draw the window frame); the corner at 10
is Alex's own value, set by eye. Nothing else on screen changes.

**Follow-up:** none

---

## 2026-12-17 — origin: hand edits on main

**What happened:** Autopilot found `hypr/satsuma.lua` modified on `main` (S6): rounding
56 → 10, overlay SUPER+C → SUPER+Tab, new SUPER+T → `kitty herdr`, and one section
header's `── … ──` rule removed. Alex chose option 2: turn them into a real change
through tokens, docs and review. The edits went to this branch as they were.

**Why / decision:** Alex's decisions: rounding 10, SUPER+Tab, SUPER+T. They replace
§6 Q4's "keep 56" (#9) and #100's "Rounding (56) stays" (noted on #100). Agent
decisions: put back the header rule, since every other header in the file has one and
the removal looked incidental; record `herdr` in dependencies.md as Alex's own tool;
no clash with existing binds (checked in `~/.config/hypr/binds/`, read-only; the
Hyprland socket wasn't reachable from the agent's shell, so `hyprctl binds` couldn't
be used).

**Follow-up:** #100 keeps only the border change.
