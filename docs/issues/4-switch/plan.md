# #4 — feat(components): Switch

Issue: https://github.com/alexander-friberg/satsuma/issues/4
Branch: `feat/4-switch`

## Goal

`shell/components/Switch.qml`: the circular switch from `components.png`, ON / OFF /
neutral, at bar size (`switchSize` 76) and compact size (`switchCompactSize` 44),
with the dip-and-crossfade toggle animation. The outline never changes.

## References

- Design doc sections: §1.1 (switches are always circles), §1.2 (outline, switch
  fills), §1.3 (motion), §4.3.1–2
- Mockup files: `docs/design/components.md` → Switch; `components.png`
  (bar switches top left, compact switches in the example card)
- Tokens used: `outline`, `outlineInBar`, `stroke`, `switchSize`,
  `switchCompactSize`, `radiusSwitch()`, `switchOn`, `switchOnRing`, `switchOff`,
  `switchOffRing`, `switchNeutral`, `durFast`, `easeEnter`, `overshoot`, `easeExit`.
  **Missing: see open questions.**
- Mockups to compare (for `visual-check`): `components.png`

## Approach

1. Docs first (own commit through the review gate): add the tokens Alex approves
   (Q1–Q4) to `tokens.md` and `Theme.qml`; replace the approximate numbers in
   **both** the `switchSize` note in `tokens.md` and `components.md` with the
   approved ones (they currently disagree with each other and with the sheet, Q1).
2. `components/Switch.qml`:
   - Outer ring: `Rectangle`, `radius: Theme.radiusSwitch(size)`, no fill,
     `border.width: Theme.stroke`, `border.color: onScrim ? outlineInBar : outline`
     (same `onScrim` as Pill/Chevron, §1.2).
   - `compact: bool` → `size` = `switchCompactSize` or `switchSize`.
   - Inner disc: circle centered, diameter = size − 2 × (`stroke` + gap), fill by
     mode, light ring (`switchRing`, bar size only; Alex Q2) drawn as the disc's
     border.
   - `neutral: bool` (default false): false = ON/OFF from `checked`, true = general
     switch (`switchNeutral`, no ring). Built as a bool rather than a `mode` string:
     there are only two modes, and a bool can't be misspelled.
   - Controlled: `checked` is set by the owner; a click emits `toggled()` (the owner
     flips the real state, e.g. Wi-Fi). No internal state to drift from the service.
   - Toggle animation (Q3): when `checked` changes, the disc dips to the toggle scale
     and back, color and ring crossfade over the same time. Half-durations are
     computed from `Theme.durFast`, so `reducedMotion` still gives 0. In neutral mode
     the dip plays too (components.md doesn't limit it to on/off); only the color has
     nothing to crossfade. Implemented as an
     explicit `SequentialAnimation` started from `onCheckedChanged` (not a Behavior
     with conditional easing, see #3 devlog).
   - Disabled: disc at `opacityDisabled`, outline unchanged (same as Pill).
3. Preview in the scratchpad (as in #3, `QT_SCALE_FACTOR` unset), visual check
   against `components.png`, plus a toggle motion test on the real file (devlog).

## New dependencies

None.

## Edge cases to test

- Toggle repeatedly and fast (click during a running toggle): animation restarts
  cleanly, ends on the right color, outline unchanged.
- `reducedMotion`: color switches instantly, no dip.
- Neutral mode: no ring; toggling `checked` plays the dip, color stays `switchNeutral`.
- Monitor scale 1.6 (crisp circles), `onScrim` outline.
- DoD data edge cases (battery, network, …) are N/A for a base component.

## Open questions

Answered by Alex (2026-12-05): Q1 yes, Q2 follow the mockup (compact: plain disc, no
ring), Q3 yes, Q4 no hover. Recorded in tokens.md, components.md and Theme.qml.

Measured from `components.png`. The bar switch on the sheet is drawn 80 wide × 76
high (stretched sideways), so the **vertical** axis is used; it matches the token 76.

| | outline | gap | light ring | fill | disc incl. ring |
|---|---|---|---|---|---|
| bar (76) | 5 | 7–8 | 5 | ≈ 41 | ≈ 51 |
| compact (≈ 43–45, token 44) | 5 | 5 | **none** | ≈ 23 | ≈ 23 |

The docs disagree with the sheet and with each other: `tokens.md` (`switchSize` note)
says "inner **fill** ≈ 48, ring gap ≈ 8, light ring ≈ 3"; `components.md` says "gap
about 8, then a filled **disc** (about 48) with a thin light ring (about 3)". Neither
matches the sheet (ring 5, fill ≈ 41). Design doc: tokens.md wins on values, so this
is reported here for Alex to decide.

1. **Gap and ring sizes.** Proposal (measured values): tokens `switchGap` 8,
   `switchCompactGap` 5 (a measured component value, off the 8 grid like
   `sliderCompactHeight`'s inset 5), `switchRing` 5. The disc is derived:
   size − 2 × (`stroke` + gap) = **50 incl. ring, fill 40** at bar size; **24** at
   compact. This replaces the "≈ 48 / ≈ 3" notes in tokens.md and components.md.
   OK? (Only the sheet shows a bar-size switch; every real use in cards.md is
   compact, so Q2 matters more.)
2. **Light ring on compact switches.** The text says ring at both sizes
   (components.md describes it with no size limit; issue #4: "ON (green + ring),
   OFF (red + ring)"), but the mockup's compact switches have **no** ring. Follow the
   mockup (plain fill at compact), or the text (ring at compact too, e.g. 2–3 px)?
3. **Toggle dip token.** components.md gives 1 → 0.8 → 1 in `durFast`; §1.3 and the
   #3 `scalePress` precedent give shrink = `easeExit`, back = `easeEnter`. Only new:
   token `scaleToggle` 0.8 (and splitting `durFast` 75/75 between the two halves).
   OK?
4. **Hover/press feedback.** No doc defines a hover state for Switch (Pill and
   IconButton have one). Proposal: none; the toggle dip is the feedback. Or should
   it get a hover like the glyphs (e.g. `scaleHoverGlyph` on the disc)?
