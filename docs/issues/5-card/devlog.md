# #5 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — visual check
Compared: `screenshots/cards-a.png` (default card with `x`; toggle card with the
compact switch) and `screenshots/cards-b.png` (long title + menu + window controls;
a 76-tall title item standing in for the launcher's search field, SearchField is #8)
vs `docs/design/cards.png`. Dummy bodies. Preview: scratchpad layer-shell panel
(`satsuma-preview`), `QT_SCALE_FACTOR` unset, region capture. Monitor scale 1.6.
Matches: outline `outline` 5, `surface` fill, `radiusCard` 20, width `cardWidth`;
title left at `cardPadding`, `x` / switch right and sharing the title row's center
(as in cards.png); 1 px white divider inset 32; body 16 below it. Card title
"Volume" measures 112 logical px wide vs 113 in cards.png, so `fontTitle` 32 in mono
matches (design doc §6 Q6, titles fine). Long title elides before the controls;
controls read menu, square, minus, x at `cardControlGap`; the 76 title item makes
the row taller and pushes the divider down instead of being cut off.
Differences: divider gap 16 above vs 20 in the mockup (**intentional**, Alex Q2);
list-row bleed to 20 not shown (ListRow is #7).

## 2026-12-05 — implementation and motion test

**What happened:** Card is a plain `Item` (no surface; #23). Open/close are
explicit animations: open = opacity and `Scale` (origin = `origin`, set by the
opener) to 1 with `easeEnter`; close = to 0 / `scaleCardOpen` with `easeExit`, then
`closed()`. Minimize animates a `reveal` factor on the divider+body section via one
Transition per direction. The section spans the full card width (clip) so rows can
draw past the padding later. The title item (search field) is reparented into a
title slot and grows the row.
Motion test on the real file under `qs` (scratchpad harness): open/close
alternating (3 full pairs plus the edge phases below): open
overshoots to ≈ 1.004 and ends at 1.000, close ends at 0.920 / opacity 0 with no
undershoot, hidden afterwards; `closed()` fires exactly once per close, also for a
close during the open animation and for a double `close()`; minimize: `reveal`
1 → 0 without undershoot, height 261 → 108 (= 32 + 44 + 32); restore overshoots to
≈ 1.05 and settles; height 261 = 32 + 44 + 16 + 1 + 16 + 120 (dummy body) + 32.
Edge cases (after the review, same harness): `reducedMotion: true` → open, minimize
and close all land instantly (opacity 1 / scale 1; height 108; opacity 0, hidden),
Config reverted after. Empty body → height 141 = 32 + 44 + 16 + 1 + 16 + 32: the
divider keeps its `cardDividerGap` below it, then the bottom padding (by the tokens;
no other stray gap).

**Follow-up:** #8: swapping `titleItem` to another item (or null) leaves the old
item in the title slot; fine for one search field, handle it if #8 needs swapping.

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
