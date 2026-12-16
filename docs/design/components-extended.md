# components-extended.png — second component sheet

![components-extended](components-extended.png)

Base components added after the first sheet ([components.md](components.md)). Same
rules: each maps to one reusable QML component in `shell/components/`, and every
value comes from [tokens.md](tokens.md).

> **Inner radius rule.** Shapes *inside a card* (rows, sliders, buttons, tiles) use
> `radiusCard` (20), not `radiusPill`. On a 38-tall element this still looks fully
> round; on 64-tall rows and 88-tall tiles it gives rounded rectangles that echo the
> card. Exception: the launcher's search field stays a full pill. Elements in the bar
> itself keep `radiusPill`. Switches are always circles.

---

## Slider — `Slider.qml`

- Outline `outline`, `stroke` 5, fill `switchNeutral` inset inside the outline. The
  fill is always fully round (radius = half its height).
- **Bar scale:** height `pillHeight` 76, radius `radiusPill`, fill inset
  `sliderInset` 8. No icon or value at bar size until a bar module needs one (Alex,
  #6; components-extended.png draws one).
- **In cards:** height `sliderCompactHeight` 38, radius `radiusCard`, fill inset
  `sliderCompactInset` 5 (fill radius 9).
- Layout in cards: icon (`iconCard`) left, slider fills the width, value (`fontLabel`,
  right-aligned, `sliderValueWidth` 48 wide) right, spaced `sliderGap` 16.
- Drag, click or scroll to change. Scroll steps `scrollStep` (5%). The fill follows
  with `durFast`, `easeExit` (no overshoot past the real value). Fill length is
  linear in the value; while the value is above 0 it is never shorter than a circle
  (a dot), at 0 there is no fill.
- **Read-only variant (meter):** same shape, no interaction. Used for battery health.

## Badge — `Badge.qml`

- Height `badgeSize` 32, min-width 32, horizontal padding 8, radius 16.
- Fill `switchNeutral`, digits `surface` color, `fontBadge` 16 bold.
- Placed on the top-right of its host pill, about 10 above and 6 outside the corner.
  A 5 px ring in the color behind it cuts it out of the outline.
- Shows 1–9, then `9+`. Hidden at 0.
- Appears: scale 0 → 1, `durFast`, `easeEnter`. Count change: small 1 → 1.15 → 1 pop.

## Search field — `SearchField.qml`

- A Pill at bar scale: `pillHeight` 76, radius `radiusPill` (the one exception to the
  inner radius rule), `stroke` 5.
- Lucide `search` at `iconCard` left, padding 28. Input text 22 px, `text` color.
- Placeholder "Search apps" in `textMuted`. Caret 3 × 28, `text`, blinking in
  500 ms steps (a blink is on/off, not an animation, so `Easing.Linear` is not involved).

## List row — `ListRow.qml`

- Height `rowHeight` 64, padding `rowPadding` 20 inside the stroke, gaps `rowGap` 16.
- Content: icon (`iconRow` 28) · label (`fontLabel`) · optional status text
  (`textMuted`, 15) · optional trailing element (compact switch, lock icon).
- **Normal:** no outline (a transparent 5 px border keeps the size stable).
- **Selected / keyboard focus / active item:** `outline`, `stroke` 5,
  radius `radiusCard`. No fill.
- Used for: Wi-Fi networks, Bluetooth devices, audio outputs, power actions, launcher
  results.
- Hover on a non-selected row: outline fades in at `opacityHover` 50%, `durFast`.
- **In a list (`RowList.qml`):** rows sit `rowSpacing` 4 apart. Inside a card they
  draw past `cardPadding` to `rowCardInset` 20 from the card's outer edge. A list has
  **one** selection outline: it starts on the active item (connected network,
  active output, Lock), ↑/↓ move it and it slides between rows (`durFast`,
  `easeEnter`). Enter or a click activates a row (Alex, #7).
- The launcher's larger rows (label 20, icon ≈ 32) are settled in the launcher
  issue (#31).

## Notification item — `NotificationItem.qml`

- App glyph (`iconRow` 28) · app name (`fontLabel`) and age (`textMuted`, 14) on one
  line · body (`textMuted`, 15, max 2 lines, then ellipsis).
- Items are separated by a 1 px rule in `outline`. No outline per item.
- Dismiss `x` (outline color) on the right, shown on the sheet. In the card the dismiss
  is reached by hover (see cards.md).
- New item: slides in from the top 16 px and fades in, `durNormal`, `easeEnter`; the
  others shift down. Dismissed: height collapses, `durFast`, `easeExit`.

## Profile tile — `ProfileTile.qml` (seen in cards.png)

- A three-way choice shown as equal tiles in a grid, gap `tileGap` 8. In a card the
  grid runs to `rowCardInset` 20 from the card's outer edge, like list rows.
- Tile height `tileHeight` 88, radius `radiusCard`. Icon (`iconRow` 28) above a label
  (14), `tileGap` 8 apart, centred in the tile.
- Selected tile: `outline`, `stroke` 5. Others: no outline; hover shows it at
  `opacityHover` 50%, `durFast`, as on list rows (Alex, #7).
- Used for the power profile (Saver / Balanced / Performance).
