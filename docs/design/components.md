# components.png — design language sheet

![components](components.png)

The base building blocks. Every bar module and card is assembled from these; nothing
draws its own outline or fill outside this set. Each entry maps to one reusable QML
component in `shell/components/`.

All values reference [tokens.md](tokens.md). Sheet is drawn on `surface` (`#2d2d2d`).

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

## Switch — `Switch.qml`

"On / Off switches, can be white if just general switch".

- A circular pill: outer ring `outline`, `stroke` 3, diameter `switchSize` 76
  (bar) or `switchCompactSize` 44 (cards).
- Inside: a gap (`switchGap` 10 at bar size, `switchCompactGap` 7 compact), then a
  filled disc. Disc diameter = size − 2 × (`stroke` + gap): 50 at bar size, with a
  light ring `switchRing` 5 (fill 40); 24 at compact size, **no light ring** (as in
  the mockup's example card):
  - ON: fill `switchOn`, ring `switchOnRing`
  - OFF: fill `switchOff`, ring `switchOffRing`
  - neutral (no on/off meaning): fill `switchNeutral`, no ring
- Toggle animation: the inner disc scales 1 → `scaleToggle` 0.8 → 1 while its color
  crossfades, `durFast` in total (down with `easeExit`, back with `easeEnter`). The
  outline never changes. No hover state: the dip is the feedback.

## Chevron (pull up / pull down) — `Chevron.qml`

- Two strokes, `outline`, `stroke` 3, rounded caps. About 70 × 38 on the sheet,
  about 34 × 16 in the inactive bar.
- Up = "open / expand", down = "close / collapse". Flip with a 180° rotation,
  `durNormal`, `easeEnter`, rather than swapping glyphs.

## Hamburger menu — `IconButton.qml` (glyph `menu`)

- Three bars, `outline`, `stroke` 3, rounded caps, about 62 × 52 on the sheet.
  Built from Lucide `menu` at `iconCard`, rendered at `stroke` 3 (see `iconStroke`).
- Used **only inside shell cards** to open card-level options.

## Expand / minimize / exit — `IconButton.qml` (glyphs `square`, `minus`, `x`)

- `outline`, `stroke` 3, about 60 × 60 each on the sheet. Built from Lucide `square`,
  `minus`, `x` at `iconCard`, rendered at `stroke` 3 (see `iconStroke`).
- Used **only in shell cards** (top-right of a card's title row), never on app
  windows. Expand = grow card (a request; the card's module decides, see Card),
  minimize = collapse to its title row, exit = close.
- Hover: glyph scales to 1.1, `durFast`, `easeEnter`.

## Card — `Card.qml`

"Example widget" on the sheet.

- Outline `outline`, `stroke` 3, radius `radiusCard` 20, fill `surface`.
- Reference size `cardWidth` 404 × 468; height follows content.
- Layout from top:
  1. Title: `fontTitle` 32, `text`, padding `cardPadding` 32. Toggle cards put their
     master switch here instead of the close `x`; the launcher puts its search field
     here instead of a title (see [cards.md](cards.md))
  2. Divider: `strokeDivider` 1, `divider` color, inset by `cardPadding`
  3. Body: compact Pills, compact Switches, lists, sliders, spaced on the 8px grid
- Title row height follows its content, at least `switchCompactSize` 44 (the
  launcher's `searchHeight` 76 search field makes it taller). Divider gap `cardDividerGap` 16 above
  and below; spacing between body items belongs to each card's body. List rows draw
  past `cardPadding` to 20 from the outer edge.
- Optional title-row controls on the right: hamburger, then window controls
  (square, minus, x; the `x` is "exit", so it isn't doubled). Spaced
  `cardControlGap` 16, also between the title and the first control; the title
  elides. On toggle cards the switch stays rightmost.
- Expand emits a request; what "grow" means is up to the card's module. Minimize
  collapses the card to its title row (`durNormal`, `easeExit`; restore
  `easeEnter`).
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

Slider, badge, search field, list row, notification item and profile tile are on the
second sheet: [components-extended.md](components-extended.md). It also defines the
**inner radius rule**: anything inside a card uses `radiusCard` (20) instead of
`radiusPill`, except the launcher search field.

Pills and switches on *this* sheet keep `radiusPill` when used in the bar. Compact
Pills inside cards follow the inner radius rule.
