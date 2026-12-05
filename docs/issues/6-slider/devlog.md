# #6 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — plan review, measurements, Alex's answers

**What happened:** first plan review: CHANGES REQUIRED. My gap measurement was off
(13; it is 14 in cards.png and 16 in components-extended.png), the bar-size icon in
components-extended.png wasn't asked about, and `moved` vs the issue's
`valueChanged` wasn't explained. Fixed, second review PASS.

**Why / decision (Alex):** tokens `sliderInset` 8, `sliderCompactInset` 5,
`sliderValueWidth` 48, `scrollStep` 0.05 (new "Input" table in tokens.md);
`sliderGap` **16**; tiny values show as a **dot** (`max(fill height, value × width)`
while value > 0); **no icon at bar size** until a bar module needs one. Recorded in
tokens.md, components-extended.md and Theme.qml.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
