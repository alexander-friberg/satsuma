# #3 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — Alex: Q5, Q6; tokens added

**What happened:** Alex answered Q5 (`chevronHoverLift` 4) and Q6 (`iconRow` 28 in
compact pills).

**Why / decision:** added to tokens.md: `chevronWidth` 34, `chevronHeight` 16,
`chevronHoverLift` 4 (Component sizes); new "States" table with `scaleHover` 1.06,
`scalePress` 0.96, `scaleHoverGlyph` 1.1, `opacityDisabled` 0.4; `iconStroke` note for
the 5 px glyph exception; `iconRow` note for compact pills. Mirrored in Theme.qml.
components.md updated to match. The Lucide `chevron-up`/`chevron-down` files stay
listed (Alex didn't ask to remove them).

**Follow-up:** none

## 2026-12-05 — plan review, Alex's answers, doc mismatch reported

**What happened:** first plan review: CHANGES REQUIRED. Missing from the plan:
`outlineInBar` for elements over the scrim, chevron hover (4 px, no token), icon size
in a compact pill, and Chevron (Shapes) vs Lucide `chevron-*` consistency with Q3.
Alex answered Q1, Q2, Q4 yes and Q3 (b) at the same time.

**Mismatch reported (design doc: tokens.md wins on values):** tokens.md implies
hamburger/window-control glyphs are Lucide at `iconCard` 32 with `iconStroke` 2
(≈ 2.7 px); components.md and the sheet show `stroke` 5. Alex chose 5 px: glyphs
render at `Theme.stroke`. Recorded in components.md in this issue's docs commit.

**Why / decision:** plan updated (onScrim, Chevron drawn as two 5 px strokes, compact
icon and chevron lift asked as Q5/Q6).

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
