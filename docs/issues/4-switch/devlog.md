# #4 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — visual check
Compared: `screenshots/switch-states.png` vs `docs/design/components.png` (switches
top left; compact switches in the example card). Preview: scratchpad layer-shell
panel `satsuma-preview` (top-right), `QT_SCALE_FACTOR` unset (design doc §1.5),
region capture only. Monitor eDP-1, scale 1.6.
Matches: outline `outline` 5, unchanged in every state; bar ON/OFF with light ring,
compact ON/OFF plain (Alex Q2); neutral `switchNeutral`, no ring; disabled disc at
`opacityDisabled`, outline unchanged; `outlineInBar` over the scrim. Measured
(physical px ÷ 1.6, ±1 px anti-aliasing): bar outline 5, gap 8, ring 5, fill 40;
compact outline 5, gap 5, disc 24, all as the tokens.
Differences: none open. The sheet's bar switch is drawn 80 wide (stretched); ours is
a circle (§1.1: switches are always circles), intentional.

## 2026-12-05 — implementation and motion test

**What happened:** `Switch.qml` is controlled (`checked` in, `toggled()` out). The
dip is a `SequentialAnimation` (to `scaleToggle` in `durFast / 2` with `easeExit`,
back to 1 in `durFast / 2` with `easeEnter`), restarted from `onCheckedChanged`;
colors crossfade via `Behavior` with a fixed `easeExit` (no conditional easing, see
#3). No ring = `border.width: 0` (no `switchCompactRing` token on purpose).
Motion test on the real file under `qs` (scratchpad harness, toggles 4× plus a
rapid double toggle): every dip bottoms at exactly 0.800 (no undershoot: easeExit),
peaks at ≈ 1.008 on the way back (overshoot: easeEnter), ends at 1.000; disc color
always ends on `switchOn`/`switchOff` matching `checked`; outline color never
changes.

**Follow-up:** none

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
