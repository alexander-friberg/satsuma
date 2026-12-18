# #123 — devlog

Newest entry first.

---

## 2026-12-18 — review: leftover wording, known limit

**What happened:** The reviewer found docs and comments that still put the status on
the pills' row (v2 README, bar-active.md, ActiveBar, BarScene, Bar).

**Why / decision:** All updated; `reach` now uses `reservedBottom` (same value).
Known limit: `satsuma.lua` takes the focused monitor's scale for all gaps and re-reads
it only on a config reload, while the row uses its own monitor's. With mixed scales, or
after a scale change until the next reload, it can be a few px off centre.

**Follow-up:** none

## 2026-12-18 — visual check

Compared: the bottom-left strip of the live shell (`grim -g`, scale 1.6) before and
after. No mockup: Alex's request replaces the mockup's height.
Measured in physical px in a 160 px high capture: frame bottom at 42, so the middle is
101. The battery's centre is at 101 and the clock's at 100 (was about 86).
Matches: distance from the left unchanged; the active pills keep their line; after
closing the active state the row is back on the new line.
Not committed: the captures (Alex's desktop).

## 2026-12-18 — the inactive row leaves the pills' line

**What happened:** v2 put the inactive status on the active pills' row (46 above the
edge). Alex wants it centred between the window frame and the screen edge.

**Why / decision:** Only the inactive row moves. The pills, `reservedBottom` and so the
window frame stay (agent decision: moving them wasn't asked for). The middle is derived
from `reservedBottom` and the window gap, not a new token. The gap is physical px
(#62), so it is divided by the monitor scale as in `hypr/satsuma.lua`.
