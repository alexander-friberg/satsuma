# #5 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — plan review, measurements, Alex's answers

**What happened:** first plan review: CHANGES REQUIRED. I had measured the divider
gaps on the Volume card only (24 below); Wi-Fi, Power and the launcher show 16
below and list rows 20 from the card's outer edge (not 32). The title row can't be a
fixed 44 (the launcher's search field is 76). Fixed and re-asked; second review
PASS. A first version of the questions with the wrong numbers had gone to Alex in
chat; corrected before he answered.

**Why / decision (Alex):** `scaleCardOpen` 0.92; divider gap 16 above and below
(`cardDividerGap`); list rows draw past the 32 padding to 20 from the edge (ListRow,
#7); `cardControlGap` 16, hamburger left of the window controls; expand is only a
request signal, minimize collapses to the title row.

**Follow-up:** #7 (rows draw past the card padding), #23 (close-then-open
sequence = 500 ms > `durMax`; card surface needs margin for the scale origin).

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
