# #84 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshots of both states (not committed: Alex's terminal behind) vs
bar-inactive.png.
Matches: the active bar's battery is now the same 68 × 28 glyph with 6 segments as
the inactive one (one segment filled at 23 % in both).
Intentional difference from bar-active.png: the large four-segment battery is gone
(Alex, #84). The mail pill moves left with the narrower battery (the row's spacing is
unchanged); #86 / #87 rework this row anyway.

## 2026-12-17 — decision

**What happened:** Alex asked for the battery to always look like the inactive one.
Done in one commit. Also the #83 review note: Bar.qml's dots surface uses
`reservedTop`.

**Why / decision:** As asked. Agent decision: the battery card keeps its own
four-segment glyph (the issue said so unless Alex objects).

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
