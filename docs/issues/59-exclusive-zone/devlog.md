# #59 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual and live check

Compared: live screenshot (not committed: it shows Alex's terminal) vs
bar-inactive.png; `hyprctl` before / during / after the dev shell.
Before: reserved `[0, 34, 0, 0]` (Noctalia's top bar only); the kitty window at y 44,
621 high. With the shell: reserved `[0, 72, 0, 38]` (top 34 Noctalia + 38, bottom
38 logical = 62 physical at scale 1.6); kitty at y 82, 545 high, clear of the dots
and the compact status with `gapsOut` around it. After `qs kill`: back to
`[0, 34, 0, 0]`.
Matches: the window frame sits between the dot row and the compact status as in the
mockup; the arc peek overlaps the frame's bottom edge as drawn.
Differences: while Noctalia runs, its 34 px top bar stacks on the dots' zone (gone
with #32).

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs).

**Why / decision:** Dots surface: `ExclusionMode.Auto` (its height is the zone).
Bottom surface: an explicit zone for the compact status only (agent decision, as the
issue lists), so the taller arc peek doesn't push windows up.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
