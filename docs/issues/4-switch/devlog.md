# #4 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — plan review, measurements, Alex's answers

**What happened:** first plan review: CHANGES REQUIRED. My measurement table used
the horizontal axis, but the bar switch on the sheet is drawn 80 × 76 (stretched),
so "fill 44" was wrong; the vertical axis (matches token 76) gives outline 5, gap 8,
ring 5, fill ≈ 41. It also flagged the unreported tokens.md vs components.md
mismatch and an invented "neutral shows nothing on toggle" behavior. Fixed, second
review PASS. (A first version of the questions with the wrong numbers had already
gone to Alex in chat; corrected before he answered.)

**Why / decision (Alex):** `switchGap` 8, `switchCompactGap` 5, `switchRing` 5
(bar only), disc derived (50 incl. ring at bar size, 24 compact); compact switches
follow the mockup: **no light ring**; `scaleToggle` 0.8; **no hover state**. The
"≈ 48 / ≈ 3" notes in tokens.md and components.md are replaced.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
