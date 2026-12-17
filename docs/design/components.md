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
> close `x`), and **Card** (glass, 320, radius 16). Pill, Chevron, Backdrop and the
> pressed ring stay v1 until the bar moves to v2 (#97, #98).

---

## Pill button — `Pill.qml`

"Button with text" on the sheet.

- Outline `outline`, `stroke` 3, fill transparent (shows whatever is behind it).
- Radius `radiusPill` (height / 2). It is always fully round, whatever the size.
- Sizes: bar `pillHeight` 56 × `pillWideWidth` 192 or `pillNarrowWidth` 104 (minimal, #87);
  in cards `pillCompactHeight` 38 × `pillCompactWidth` 132.
- Content: text (`fontLabel`, `text`), one icon (`iconPill` in the bar, `iconRow` in
  compact pills), or a row of icons
  (the quick-settings group is one Pill holding four icons).
- States:
  - hover: content scales to 1.06, `durFast`, `easeEnter`
  - press: whole pill scales to 0.96, `durFast`, `easeExit`, then back with `easeEnter`
  - disabled: content at 40% opacity, outline unchanged

## Toggle — `Toggle.qml` (v2, #95; replaces v1's Switch)

- Track `toggleWidth` × `toggleHeight` (30 × 18), fully round. Off: `fillSelected`;
  on: `accent`. The colour crossfades, `durFast`, `easeExit`.
- Knob `toggleKnob` 14, `toggleKnobColor` white, `toggleInset` 2 inside the track,
  shadow `toggleShadow` (0 1 3, black .35). It travels 12, `durFast`, `easeEnter`
  (OutBack).
- Controlled: the owner sets `checked` and flips it on `toggled()`. Disabled at
  `opacityDisabled`.
- `switchOff`, `switchNeutral`: still used outside toggles (battery low, badge),
  see tokens.md.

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

The active state's background (bar-active.md → Background): `wallpaperDim` over the
whole screen, which Hyprland blurs behind (#9), and the bottom `scrim` gradient,
transparent → `scrim`, `scrimHeight` high. Fills only, no outline. The overlay fades it
in and out (#20).

## Pressed ring — `PressedRing.qml`

Marks the bar icon whose card is open (context-volume-card.md): a circle
`pressedRing` 40 across (#87), stroke `pressedRingStroke` 3 in `outlineInBar`, centred on
the icon, no fill. Shown while that card is open, hidden otherwise (#23).

## More components

Slider, badge, search field, list row, notification item and segmented control are on the
second sheet: [components-extended.md](components-extended.md). It also defines the
**inner radius rule**: anything inside a card uses `radiusCard` (20) instead of
`radiusPill`, except the launcher search field.

Pills and switches on *this* sheet keep `radiusPill` when used in the bar. Compact
Pills inside cards follow the inner radius rule.
