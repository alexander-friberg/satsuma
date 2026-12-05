# #6 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — visual check
Compared: `screenshots/sliders.png` vs `docs/design/components-extended.png` (Slider)
and `docs/design/cards.png` (Volume / Brightness rows, Battery health meter).
Left: bar size 62%, card rows volume 62% / sun 40% with value, meter 91%. Right:
2% (dot), 0%, 100%, disabled 70%, bar size `onScrim` over black. Preview:
scratchpad layer-shell panel, `QT_SCALE_FACTOR` unset, region capture, scale 1.6.
Matches: outline 5 in `outline`, track 38 / 76, fill inset 5 / 8 (fill 18 / 50,
fully round), card layout icon 32 → 16 → track 228 → 16 → value 48 right-aligned
(340 total), fills linear (bar 62% = 194.7 of 314, meter 91% = 291.2 of 320, as
measured in the mockups); disabled dims fill, icon and value, outline unchanged.
Differences: track 4 px shorter than cards.png (gaps 16 vs 14, **intentional**,
Alex Q2); no icon at bar size (**intentional**, Alex Q4); fill shorter than a
circle below ≈ 8.5% shows as a dot (**intentional**, Alex Q3).

## 2026-12-05 — implementation and input test

**What happened:** first version used one animated `level` with
`Behavior { enabled: !dragging }`; the test showed the first drag frame still
animating (fill at 0.25 while the pointer was at 0.8): the Behavior's `enabled`
and the binding update in no guaranteed order. Fixed by splitting: `glide` (follows
`value`, animated) and `level = dragging ? dragValue : glide`. Input handling lives
in small functions on the MouseArea (`press`, `dragTo`, `release`, `wheelBy`), so
it can be tested headless.
Input test on the real file under `qs` (owner sets `value` on `moved`, like a
service): wheel notch +0.05; 20 notches clamp at 1 (10 `moved`, none past the end);
more wheel at max emits nothing; touchpad deltas add up (4 × 30 = one step, the
rest carries: +30 then −360 → 0.55 → 0.45); wheel to 0 → fill hidden; 1% → 18 × 18
dot; click 25% → `moved(0.25)`, fill glides 0.08 → 0.25 with no overshoot; drag
to 80% → fill there in the same frame; drag past either end → 0 / 1; release →
value text 100%; meter → MouseArea disabled; disabled → fill opacity 0.4.
`reducedMotion` (on a copied config folder, not the repo's): click jumps straight
to 0.25.
Real pointer events (press / drag / wheel through Wayland) are not simulated; the
handlers only forward to the tested functions.

**Follow-up:** none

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
