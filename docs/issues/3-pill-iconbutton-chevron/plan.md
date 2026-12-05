# #3 — feat(components): Pill, IconButton and Chevron

Issue: https://github.com/alexander-friberg/satsuma/issues/3
Branch: `feat/3-pill-iconbutton-chevron`

## Goal

The base outlined button shapes from `components.png`: `Pill.qml`,
`IconButton.qml` and `Chevron.qml` in `shell/components/`, reading every value from
Theme.

## References

- Design doc sections: §1.1 (rounding), §1.2 (outline), §1.3 (motion), §1.4 (icons),
  §4.3.1–2
- Mockup files: `docs/design/components.md`, `components-extended.md` (inner radius
  rule)
- Tokens used: `outline`, `outlineInBar`, `text`, `stroke`, `radiusPill()`, `radiusCard`,
  `pillHeight`, `pillWideWidth`, `pillNarrowWidth`, `pillCompactHeight`,
  `pillCompactWidth`, `fontFamily`, `fontLabel`, `fontWeight`, `iconBar`, `iconCard`,
  `iconStroke`, `durFast`, `durNormal`, `easeEnter`, `overshoot`, `easeExit`,
  `icon()`, plus new: `scaleHover`, `scalePress`, `scaleHoverGlyph`,
  `opacityDisabled`, `chevronWidth`, `chevronHeight`, `chevronHoverLift` (Alex,
  Q1, Q2, Q5); `iconRow` in compact pills (Q6).
- Mockups to compare (for `visual-check`): `components.png` (pill, chevron,
  hamburger, window controls)

## Approach

0. Docs first (separate commit through the review gate): add the Q1/Q2/Q5 tokens
   to `tokens.md` (chevron sizes under Component sizes, a new "States" table under
   Motion) and `Theme.qml`; record the 5 px glyph stroke (Q3) in `iconStroke`'s note
   and `components.md`, and `iconRow` for compact pills (Q6).
1. `components/Icon.qml` (Alex, Q4): a bundled Lucide SVG at a given size, tinted to
   a Theme color (`text` by default, `outline` for glyphs), with an optional rendered
   stroke width in px (glyphs: `Theme.stroke`, i.e. Lucide stroke
   `stroke * 24 / size`, 3.75 at `iconCard` 32; Alex, Q3). Rendering approach
   (`VectorImage`, `MultiEffect` colorization, or drawing the SVG paths with
   `QtQuick.Shapes`) is decided by trying them for crisp output and logged.
   **Built:** SVG text via `FileView`, recolored and re-stroked, shown as a data-URL
   `Image` (see devlog). Stroke conversion via `Theme.lucideStroke(px, size)`.
2. `components/Pill.qml`:
   - `Rectangle`, transparent fill, `border.width: Theme.stroke`,
     `border.color: onScrim ? Theme.outlineInBar : Theme.outline`. `onScrim: bool`
     is set by the bar modules (design doc §1.2: outlines over the bar's scrim use
     `outlineInBar`). Independent of `inCard`.
   - `size`: `"wide" | "narrow" | "compact"` → `pillWideWidth`/`pillNarrowWidth`
     × `pillHeight`, or `pillCompactWidth` × `pillCompactHeight`.
   - `inCard: bool` (set by the parent context): `radius` =
     `inCard ? Theme.radiusCard : Theme.radiusPill(height)`.
   - Content: `text` (Label in `fontLabel`, `text`), `icon` (one `Icon` at
     `iconBar` for bar sizes, `iconRow` for compact; Alex Q6), or a default content
     slot for an icon row. Content hover scales the whole content (the
     quick-settings icon row scales as one; per-icon hover is not part of Pill).
   - States: hover → content scale (Q1), `durFast`, `easeEnter`; press → whole pill
     scale (Q1), `durFast`, `easeExit`, release back with `easeEnter`; disabled →
     content opacity (Q1), outline unchanged.
   - Signals: `clicked`, plus pass-through of right-click and wheel for the
     quick-settings pill later.
3. `components/IconButton.qml`: `glyph` (`menu`, `square`, `minus`, `x`) drawn with
   `Icon` in `outline` at `iconCard`, rendered stroke `stroke` (Q3); hover → glyph
   scale `scaleHoverGlyph`, `durFast`, `easeEnter`; `clicked`. Click area = the
   glyph's `iconCard` box (no extra token).
4. `components/Chevron.qml`: two strokes drawn with `QtQuick.Shapes` in
   `chevronWidth` × `chevronHeight`, `stroke` 5, round caps (components.md; same
   5 px look as Alex's Q3 answer, so not the Lucide `chevron-*` files).
   Color `onScrim ? outlineInBar : outline` (it sits next to the arc peek, which is
   `outlineInBar`). `direction: "up" | "down"` → rotation 0/180, `Behavior` with
   `durNormal`, `easeEnter`. Hover: lifts `chevronHoverLift`, `durFast`, `easeEnter`
   (Alex Q5).
5. Dev preview (not shipped): a throwaway layer-shell `PanelWindow`
   (`satsuma-preview`, top-right corner, so no workspace switch is needed) showing
   each component's static states, for `visual-check`. Lives in the scratchpad as a
   config that symlinks `shell/`'s folders, so nothing lands in the repo.
6. Visual check against `components.png`, screenshots into the issue folder.
7. Remove `shell/components/.gitkeep`.

## New dependencies

None (`QtQuick.Effects`, `QtQuick.Shapes`, `QtQuick.VectorImage` ship with Qt 6).

## Edge cases to test

DoD edge cases mostly N/A (no data). Applicable:
- `reducedMotion: true`: hover/press/rotate jump without animation.
- Monitor scale ≠ 1: strokes and icons stay crisp (check on any scaled output, or
  log as not testable if none is connected).
- Disabled pill: no hover/press reaction, content at disabled opacity.
- Pill `inCard` true vs false at compact size (38 tall: both look round, per the
  inner radius rule).

## Open questions

Answered by Alex (2026-12-05): Q1 yes (names as proposed), Q2 yes, Q3 **(b)**: glyphs
render at a 5 px stroke (this overrides the thin stroke tokens.md implies; mismatch
reported in the devlog), Q4 yes, Q5 yes (`chevronHoverLift` 4), Q6 `iconRow` 28. Reviewer notes: Q2 was already settled by
bar-inactive.md (34 × 16 is the chevron's only placement); only the token names were
new.

1. **Missing state values.** `components.md` gives them, `tokens.md` doesn't have
   them: pill hover content scale **1.06**, pill press scale **0.96**, disabled
   content opacity **40%**, IconButton hover glyph scale **1.1**. Proposal: add
   `scaleHover` 1.06, `scalePress` 0.96, `scaleHoverGlyph` 1.1, `opacityDisabled` 0.4
   to tokens.md (Motion / new "State" section) and Theme. OK, and those names?
2. **Chevron size.** `components.md`: "about 70 × 38 on the sheet, about 34 × 16 in
   the inactive bar". Which is the real size (the sheet is drawn larger)? Proposal:
   tokens `chevronWidth` 34, `chevronHeight` 16, and the sheet size is just the
   drawing scale. OK?
3. **Glyph size and stroke conflict.** `components.md` says hamburger and window
   controls are `stroke` 5 at about 60 × 60 (62 × 52 hamburger). `tokens.md` says
   those glyphs are Lucide at `iconCard` 32 with `iconStroke` 2 (Lucide units), which
   renders ≈ 2.7 px, not 5. Per the design doc, tokens.md wins on values, but the
   sheet clearly shows heavy strokes. Which one: (a) Lucide at `iconCard` 32,
   stroke 2 (thin), (b) Lucide at `iconCard` 32 with stroke scaled so it renders
   5 px (stroke ≈ 3.75 Lucide units), or (c) something else?
4. **`Icon.qml` helper.** Pill, IconButton and later components all need a Lucide SVG
   tinted to `text` or `outline`; plain `Image` can't recolor `currentColor`. A small
   `components/Icon.qml` (no outline, no fill, just the tinted glyph) is a new file
   not named in §1.1. OK to add it as a base component?
5. **Chevron hover lift.** `bar-inactive.md`: "Hover over the chevron: it lifts 4 px,
   `durFast`, `easeEnter`." 4 is not in tokens.md and not on the 8 grid (it's a
   measured/specified component value, not a new gap). Proposal: token
   `chevronHoverLift` 4. OK?
6. **Icon size in a compact pill.** components.md says pill icons are `iconBar` 44,
   but a compact pill is only 38 tall. Which size inside compact pills: `iconRow` 28
   or `iconCard` 32? (Proposal: `iconRow` 28, leaves 5 px stroke + a little air.)
