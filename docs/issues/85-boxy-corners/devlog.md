# #85 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshot of a lone kitty window (not committed: Alex's terminal) vs
bar-inactive.png.
Matches: corner size unchanged (radiusFrame 56); `getoption
decoration:rounding_power` = 4, `configerrors` empty.
Intentional difference: the corner is a squircle, flatter edges that turn later,
where the mockup draws a circular arc (Alex, #85).
Not related: the lone window has no border, from Alex's own lone-window rules (known
since #9 / #62).

## 2026-12-17 — decision

**What happened:** Q1 answered by Alex: squircle via `decoration.rounding_power`,
about 4, final value by eye. Implemented as new token `radiusFramePower` 4; the
change was applied live in the previous run before the commit (Hyprland reloads
from the repo).

**Why / decision:** As agreed. Agent decision, Alex to confirm: the value stays 4
until Alex says it should be boxier (higher) or rounder (lower).

**Follow-up:** none
