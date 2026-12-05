# #5 — feat(components): Card

Issue: https://github.com/alexander-friberg/satsuma/issues/5
Branch: `feat/5-card`

## Goal

`shell/components/Card.qml`: the container every popup uses: outline, `surface`
fill, `radiusCard`, title row + 1 px divider + body slot, title-row variants and
controls, and the open/close animation from an origin the opener sets.

## References

- Design doc sections: §1.1 (rounding, window controls only on shell cards), §1.2,
  §1.3, §3.4 (cards), §4.3.1–2
- Mockup files: `components.md` → Card, `cards.md` → Title row / Placement,
  `context-volume-card.md`, `context-launcher.md` (search field in the title slot,
  width 640)
- Tokens used: `outline`, `surface`, `stroke`, `radiusCard`, `cardWidth`,
  `launcherWidth` (by the launcher, not Card), `cardPadding`, `fontFamily`,
  `fontTitle`, `fontWeight`, `text`, `divider`, `strokeDivider`, `switchCompactSize`,
  `iconCard`, `durNormal`, `easeEnter`, `overshoot`, `easeExit`, and (added for
  this issue, Alex) `scaleCardOpen`, `cardDividerGap`, `cardControlGap`. Uses
  `IconButton` and `Switch` (#3, #4).
- Mockups to compare (for `visual-check`): `cards.png` (structure: title row,
  divider, body spacing; dummy bodies), `components.png` ("Example widget")

## Approach

1. Docs first (own commit through the review gate): tokens Alex approves (Q1–Q3) in
   `tokens.md` + `Theme.qml`, `components.md` Card section updated.
2. `components/Card.qml` (a plain `Item`, not a window: placement and the
   layer-shell surface are #23):
   - Background `Rectangle`: `surface`, `radiusCard`, `border` `stroke` in `outline`.
   - `implicitWidth: Theme.cardWidth` (owner may set another width, e.g. the
     launcher's `launcherWidth`); height follows content.
   - Padding `cardPadding` 32 from the outer edge for the title row, divider and
     non-row body content (measured 32 at the top and sides; the bottom measures
     ≈ 23–27, within tokens.md's "≈ 27–35, rounded to 32", so 32 is kept). List rows
     draw past the padding to 20 from the outer edge (Alex Q2; done by ListRow, #7).
   - Title row: height follows its content, minimum `switchCompactSize` 44 (derived:
     the compact switch is the tallest standard control; the `x` and the switch
     share the row center in cards.png). The launcher's search field (`pillHeight`
     76, context-launcher.png) makes the row taller instead of being cut off. No new
     token.
     - left: title `Text` (`fontTitle`, `text`) or, when `titleItem` is set, that
       item full-width instead of the title (launcher search field);
     - right, `titleControl`: `"close"` (default, `IconButton` `x`), `"switch"`
       (compact `Switch`; `checked`, `enabled` and `toggled()` passed through, so a
       missing Bluetooth adapter can disable it), or `"none"`;
     - optional controls before it: `showWindowControls` (square, minus, then the
       `x` as "exit", left → right as drawn in components.png), `showMenu`
       (hamburger, left of the trio; Alex Q3), spaced `cardControlGap`;
     - the title elides when it would reach the controls (`cardControlGap`).
   - Divider: `strokeDivider` in `divider`, inset `cardPadding`, `cardDividerGap`
     above and below.
   - Body: `default property alias` into an `Item` below the divider. Spacing
     between body items belongs to each card's module (bodies differ: rows, sliders,
     tiles); Card only places the body (Q2).
   - Signals: `closeRequested()`, `menuRequested()`, `expandRequested()`,
     `toggled()`; minimize handled per Q4.
   - Open/close: `open()` / `close()`; scale `scaleCardOpen` → 1 and opacity 0 → 1,
     `durNormal`, `easeEnter`; close the reverse with `easeExit`. Origin: `origin`
     point (card coordinates) set by the opener, used as the `Scale` transform's
     origin. Explicit `ParallelAnimation`s per direction (no conditional easing,
     #3 devlog). `closed()` signal after the exit finishes, so the owner can hide
     the surface.
   - Minimize/restore (Q4): explicit per-direction animations too.
3. Preview in the scratchpad: three dummy cards (default/close, toggle with switch,
   launcher-style title slot) + an open/close loop; visual check vs `cards.png`
   (incl. card titles in mono at `fontTitle` 32, design doc §6 Q6);
   motion test on the real file (alternate open/close 4×: open overshoots,
   close doesn't).

## New dependencies

None.

## Edge cases to test

- Open/close quickly (close during the open animation): ends hidden, `closed()`
  fires once.
- `reducedMotion`: appears/disappears instantly.
- Title longer than the space before the controls: elides, doesn't push the `x` out.
- Empty body: card is title row + divider + padding, no stray gap.
- Monitor scale 1.6.

## Open questions

Answered by Alex (2026-12-05): Q1 yes (`scaleCardOpen` 0.92); Q2 **16 above** the
divider, 16 below as proposed → one token `cardDividerGap` 16; **rows draw past** the
32 padding (body stays at `cardPadding`; the 20 px row inset is ListRow's job, #7,
no Card token); Q3 yes (`cardControlGap` 16, hamburger left of the trio); Q4 yes
(Card emits `expandRequested()`, implements minimize). Recorded in tokens.md,
components.md and Theme.qml.

Measured from `cards.png` and `context-launcher.png` (first review caught that my
first measurement used only the Volume card):

| | title row → divider | divider → first body element | body element inset from outer edge |
|---|---|---|---|
| Volume (slider) | 20 | 24 | 32 (slider icon) |
| Wi-Fi (list rows) | 20 | **16** | **20** (row outline) |
| Power (list rows) | — | — | **20** |
| Launcher (rows) | 20 (below the 76 search field) | **16** | **20** |

Divider and title are always 32 from the outer edge.

1. **Open scale token.** components.md and the issue fix the value at 0.92; only the
   name is new: `scaleCardOpen` 0.92. OK?
2. **Divider gaps and row inset.**
   - Above the divider: 20 measured everywhere (off the 8 grid). Use **16** or
     **24**?
   - Below: proposal: Card puts **16** below the divider (the row cards); a module
     that needs more (Volume's slider, 24) adds it itself. One token
     `cardDividerGap` if above and below are equal, otherwise two.
   - Rows sit **20** from the card's outer edge, i.e. 12 further out than the 32
     padding. Proposal: token `cardRowInset` 20; Card's body area spans to 20 on
     each side; content that isn't a list row (sliders, labels) is indented to 32 by
     its module (Card exposes the difference). Or keep the body at 32 and let rows
     draw past it?
3. **Title-row controls.** components.png fixes the window controls as square,
   minus, x (left → right). Open: where the hamburger goes (proposal: left of the
   trio, so the `x` stays rightmost) and the spacing between controls and between
   the title and the first control (proposal: one token `cardControlGap` 16, grid).
   On toggle cards with extra controls the switch stays rightmost. OK?
4. **Expand / minimize behavior.** components.md: "Expand = grow card, minimize =
   collapse to its title row". Minimize is clear (Card hides divider + body,
   `durNormal`, `easeExit`; restore `easeEnter`). "Grow card" isn't defined (how
   big?). Proposal: Card only emits `expandRequested()`; the card's module decides
   what expanding means, when one needs it. OK?

Out of scope, noted for #23 (card placement): context-volume-card.md's "close the
current card, then open the new one" adds up to 2 × `durNormal` = 500 ms, over
`durMax` 350 "for sequences too" (§1.3). Also, a `Scale` origin below the card makes
the scaled card spill a few px past its bounds, so the card surface needs margin.
