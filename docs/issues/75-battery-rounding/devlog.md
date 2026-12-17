# #75 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — rule, check and visual check

**What happened:** Alex answered Q1 on #75 in chat ("ok"): round to nearest, at least
one segment above 0%. Values of the rule (same formula in Python): 4 segments: 0 → 0,
1% → 1, 12% → 1, 35% → 1, 50% → 2, 62% → 2, 78% → 3, 90% → 4, 100% → 4; 6 segments:
5% → 1, 35% → 2, 78% → 5.
Live at 32% (screenshots not committed): the compact status battery shows 2 of 6,
the battery card 1 of 4 (was 2 of 4 with `ceil`). Lint clean.

**Why / decision:** As decided by Alex; the "at least one" keeps a nearly empty
battery from looking empty.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
