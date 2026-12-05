# #6 — feat(components): Slider and read-only meter

Issue: https://github.com/alexander-friberg/satsuma/issues/6
Branch: `feat/6-slider`

## Goal

`shell/components/Slider.qml`: value slider at bar size (76, full pill, fill inset
8) and card size (38, `radiusCard`, fill inset 5), with drag / click / scroll input
(scroll ±5%), the fill following with `durFast` + `easeExit`; plus the read-only
meter variant (same look, no input).

## References

- Design doc sections: §1.1 (rounding, inner radius rule), §1.2, §1.3, §4.3.1–2
- Mockup files: `components-extended.md` → Slider; `cards.md` (Volume, Brightness
  with warmth slider, Battery health meter); `cards.png`
- Tokens used: `outline`, `outlineInBar`, `stroke`, `switchNeutral`, `pillHeight`,
  `radiusPill()`, `sliderCompactHeight`, `radiusCard`, `iconCard`, `fontLabel`,
  `fontFamily`, `fontWeight`, `text`, `durFast`, `easeExit`, `opacityDisabled`,
  `icon()`, and (added for this issue, Alex) `sliderInset`, `sliderCompactInset`,
  `sliderValueWidth`, `sliderGap`, `scrollStep`.
- Mockups to compare (for `visual-check`): `components-extended.png` (Slider),
  `cards.png` (Volume / Brightness rows, Battery health meter)

## Approach

1. Docs first (own commit through the review gate): the tokens Alex approves in
   `tokens.md` + `Theme.qml`, `components-extended.md` updated.
2. `components/Slider.qml`:
   - `compact: bool` → height `sliderCompactHeight` 38 (radius `radiusCard`, fill
     inset 5) or `pillHeight` 76 (radius `radiusPill`, fill inset 8). Inset is
     measured from the outline's inner edge (cards.png: outline 5, gap 5, fill 18).
   - Track: `Rectangle`, no fill, `border` `stroke` in `outline` (`onScrim` →
     `outlineInBar`, as Pill/Switch).
   - Fill: `switchNeutral`, fully round: radius = half the fill height (that is the
     documented "fill radius 9" at compact size: 18 / 2; 25 at bar size), so no
     separate radius token. Width = `max(fill height, value × fill area width)` while
     `value > 0`, nothing at 0 (Alex Q3: a dot). This keeps 40 / 62 / 70 / 91% exactly
     as drawn (the mockup fills are linear) and only differs below ≈ 8.5% (compact)
     / 16% (bar), where the fill stays a circle.
   - Controlled: `value` in (0–1, set by the owner from the service), `moved(real
     newValue)` out on drag / click / scroll (scroll ± `scrollStep`, an absolute
     0.05, clamped 0–1). The owner sets `value`; the fill follows. Same pattern as
     Switch (#4). (The issue says "`valueChanged` out"; a property named `value`
     already emits `valueChanged` whenever the owner sets it, so user input gets
     its own signal, `moved`, to keep "user changed it" apart from "service
     changed it".)
   - Wheel: one step per 120 units of `angleDelta.y`; smaller deltas (touchpads,
     high-resolution wheels) are added up until they reach a step.
   - Fill follows `value` with `durFast`, `easeExit` (`Behavior` with a fixed
     easing is fine here: one direction-independent curve, no overshoot, as
     specified).
   - While dragging, the fill tracks the pointer directly (no animation lag), and
     `moved()` fires continuously.
   - Optional card layout (components-extended.md): `icon` (Lucide name, `iconCard`)
     left, track in the middle, `showValue` → value text (`fontLabel`, `text`,
     right-aligned, `sliderValueWidth`) right, as `NN%`. Gaps `sliderGap` 16 (Alex
     Q2). Bar size: no icon, no value (Alex Q4).
   - `readOnly: bool` → the meter: same look, no MouseArea / wheel.
   - Disabled: fill and content at `opacityDisabled`, outline unchanged (as Pill).
3. Preview in the scratchpad (copied config folder for `reducedMotion` tests, not the
   repo's Config.qml), visual check vs components-extended.png and cards.png;
   input test on the real file (click, drag, scroll steps, clamping, read-only
   ignores input, `moved` values).

## New dependencies

None.

## Edge cases to test

- Value 0, 1, and tiny values (1–3%): fill shape (Q3).
- Scroll at 0 / 100: clamps, no `moved()` beyond range.
- Rapid scroll: each wheel notch is ±0.05 absolute (5 percentage points), clamped;
  small touchpad deltas add up to a step.
- Meter (Battery health: compact, full width, no icon, no value): clicks, drags and
  scrolls do nothing.
- `reducedMotion`: fill jumps.
- Monitor scale 1.6; `onScrim`.
- DoD data edge cases N/A for a base component.

## Open questions

Measured (re-checked by the reviewer; my first gap numbers were off):
- `cards.png`, Volume / Brightness rows: track 38 tall, outline 5, gap 5, fill 18
  (so "fill radius 9" is just a fully round fill); icon box (`iconCard` 32) →
  track **14**, track → value box (48) **14**: 32 + 14 + 232 + 14 + 48 = 340, the
  content width. Fills are linear (62% → 61.8%, 40% → 40.1%, 70% → 69.8%).
- `components-extended.png` (the issue's acceptance mockup): compact icon → track
  **16**; bar slider 76 tall, outline 5, inset 8, fill 50, drawn with an icon
  (≈ `iconBar` 44) about 24 left of the track.
- Battery health meter: compact, full content width 340, no icon, no value.

Answered by Alex (2026-12-05):
1. Yes: tokens `sliderInset` 8, `sliderCompactInset` 5, `sliderValueWidth` 48,
   `scrollStep` 0.05 (in tokens.md; used for the quick-settings scroll too, §3.3).
   No fill-radius token (always half the fill height).
2. **16** for the card-layout gaps (`sliderGap`): what components-extended.png
   shows; the track ends up 4 px shorter than in cards.png (2 × 2).
3. **Dot**: `max(fill height, value × width)` while `value > 0`, nothing at 0.

Answered by Alex (2026-12-05): Q4 **(b)**, no icon slot at bar size for now.

4. **Icon at bar size.** components-extended.png draws the bar-scale slider with an
   icon (≈ 44, ≈ 24 from the track); components-extended.md only describes the
   icon layout "in cards", and no bar mockup uses a bar-scale slider yet (tokens.md
   only names one under `radiusPill`). Options: (a) bar size gets the same optional
   icon, at `iconBar` 44 with a gap of **24** (grid; one more token
   `sliderBarGap`), no value text; (b) bar size has no icon slot until a bar module
   needs one. Proposal: (b), nothing uses it yet.
