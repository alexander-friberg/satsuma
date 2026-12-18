# components.png — design language sheet

![components](components.png)

The base building blocks. Every bar module and card is assembled from these; nothing
draws its own outline or fill outside this set. Each entry maps to one reusable QML
component in `shell/components/`.

All values reference [tokens.md](tokens.md). Sheet is drawn on `surface` (`#2d2d2d`).

> **v2 (#95).** The card parts are now v2: see the
> [v2 spec §6](v2/README.md#6-card-components--card-componentspng) and tokens.md
> → *v2 card components*. Here that supersedes **Switch** (now `Toggle.qml`),
> **Hamburger** and **window controls** (removed; `IconButton.qml` is only the
> close `x`), and **Card** (glass, 320, radius 16). Since #97 / #98 the **Pill** is the
> v2 bar pill, the **Chevron** the thin v2 one, and the **Backdrop** v2's; the
> **pressed ring** is gone (a lit quick-settings segment replaces it).

---

## Pill — `Pill.qml` (v2 bar pill, #98)

- Thin glass: `pillHeight` 36, radius `radiusBarPill` 10, fill `glassFillBar`
  (Hyprland blurs behind the bar layer), 1 px `glassBorderBar`.
- Content: an `icon` (`iconPill` 16 at `pillIconStroke` 1.75, `textPrimary`), a
  `text` (`fontRow` 13), both (icon then text, `pillContentGap` 6 apart), or items
  put inside (the battery glyph, the quick-settings segments). The owner sets the
  width (bar-active.md).
- Press: the pill shrinks to `scalePress` (`durFast`, `easeExit`) and springs back
  (`easeEnter`). Used only in the active bar.

## Toggle — `Toggle.qml` (v2, #95; replaces v1's Switch)

- Track `toggleWidth` × `toggleHeight` (30 × 18), fully round. Off: `fillSelected`;
  on: `accent` with the knob in `textOnAccent` (#125). The colours crossfade, `durFast`, `easeExit`.
- Knob `toggleKnob` 14, `toggleKnobColor` white, `toggleInset` 2 inside the track,
  shadow `toggleShadow` (0 1 3, black .35). It travels 12, `durFast`, `easeEnter`
  (OutBack).
- Controlled: the owner sets `checked` and flips it on `toggled()`. Disabled at
  `opacityDisabled`.
- `switchOff`: still used outside toggles (battery low), see tokens.md.

## Chevron (pull up / pull down) — `Chevron.qml`

- Two strokes, `outline`, `stroke` 3, rounded caps. About 70 × 38 on the sheet,
  about 34 × 16 in the inactive bar.
- Up = "open / expand", down = "close / collapse". Flip with a 180° rotation,
  `durNormal`, `easeEnter`, rather than swapping glyphs.

## Close `x` — `IconButton.qml`

- Lucide `x` at `iconClose` 14, `textSecondary`. Hover: scale to 1.1, `durFast`,
  `easeEnter`.
- The close `x` of a card's title row and the dismiss `x` of a notification tile.
- v2 has **no hamburger and no window controls** (square, minus): Alex, #96 Q1.

## Card — `Card.qml`

v2 ([v2 spec §6](v2/README.md), card-components.png).

- Frosted glass: fill `glassFill` (Hyprland blurs behind the `satsuma-card` layer),
  1 px `glassBorder` hairline, shadow `shadowCard` (0 12 32, black .40, drawn
  behind the glass; agent decision #95). Radius `radiusCard` 16.
- Width `cardWidth` 320; height follows content. Padding `cardPadding` 16.
- Layout from top:
  1. Title row, `cardTitleHeight` 24: title `fontEmphasis` 14 / `fontWeightSemiBold`,
     `textPrimary`, eliding; then an optional trailing item (`trailingItem`: a
     value, a text button); toggle cards' master `Toggle`; the close `x`. Items
     `cardControlGap` 8 apart. `titleControl` "close" (x), "switch" (toggle, then
     x), "none". The launcher puts its search field in the title's place
     (`titleItem`), which makes the row taller.
  2. Separator: `strokeDivider` 1, `separator`, inset by `cardPadding`,
     `cardDividerGap` 10 above and below.
  3. Body: its own layout per card (cards.md, #96). List rows draw past
     `cardPadding` to `rowCardInset` 8 from the card's edge.
- Open: scale `scaleCardOpen` 0.92 → 1 and opacity 0 → 1 from the button that
  opened it, `durNormal`, `easeEnter`. Close: reverse with `easeExit`.

---
- **Switching** straight to another card (cards.md): exit, then enter, both at
  `durFast`, so the switch stays ≤ `durMax` (§1.3; agent decision, #23).

## Backdrop — `Backdrop.qml`

The active state's background (bar-active.md → Background; v2, #98): `wallpaperDim`
(black .38) over the whole screen, which Hyprland blurs behind (#9), and the bottom
gradient, transparent → `scrimBar` (black .55), `scrimHeight` 280 high. Fills only,
no outline. The overlay fades it in and out (#20).

## Highlight plate — `HighlightPlate.qml` (v2, #98)

A `fillPressed` plate that fades in while `lit` (`durFast`, `easeExit` both ways).
The owner sizes it and sets the radius: the hovered launcher icon's `arcIconHit` 48
circle, a lit quick-settings segment (`radiusQuickSegment` 7).

## Name tag — `NameTag.qml` (v2, #98)

`fontCaption` 11 text on a `glassFill` chip, `nameTagHeight` 22, padding
`nameTagPadding` 8, radius `radiusNameTag` 4, 1 px `glassBorder`; fades in while
shown (`durFast`). The hovered arc icon's app name, `nameTagGap` 8 above its circle.

## More components

Slider, meter, search field, list row, notification tile and segmented control are on the
second sheet: [components-extended.md](components-extended.md). It also defines the
**inner radius rule**: anything inside a card uses `radiusCard` (20) instead of
`radiusPill`, except the launcher search field.

Pills and switches on *this* sheet keep `radiusPill` when used in the bar. Compact
Pills inside cards follow the inner radius rule.
