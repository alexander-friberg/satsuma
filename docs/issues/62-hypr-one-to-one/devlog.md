# #62 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — built and checked live

**What happened:** Dry run at scale 1.6: border 4, gaps 10, rounding 35; at scale 1:
6, 16, 56. Live after `hyprctl reload` (Alex approved): `configerrors` empty,
`getoption` border_size 4, gaps_out 10 10 10 10, rounding 35. Border 6 / 1.6 = 3.75
→ 4 (nearest px). Not tested: a cold login, where `hl.get_monitors()` may be empty
while the config is first parsed; the code then falls back to scale 1 (6 / 16 / 56)
until the next reload. Check at the next login.

**Why / decision:** Alex: "divide by scale" (chat, after #20 made the shell 1:1).
Hyprland options are global, so one scale (the focused monitor's) is used; mixed
scales are #32's concern.

**Follow-up:** none

## 2026-12-17 — visual check

Compared: live screenshot (one kitty window; not committed, it shows Alex's terminal)
vs bar-inactive.png.
Matches: corner radius ≈ 56 physical px like the mockup's frame; gaps 16 physical px
(window at x 10 logical).
Differences: no border on the single window: Alex's own lone-window rules (`w[tv1]`,
`f[1]`), as in #9; intentional (Alex's config).

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
