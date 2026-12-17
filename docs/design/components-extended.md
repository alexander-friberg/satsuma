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

- Outline `outline`, `stroke` 3, fill `switchNeutral` inset inside the outline. The
  fill is always fully round (radius = half its height).
- **Bar scale:** height `pillHeight` 56, radius `radiusPill`, fill inset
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

- Height `badgeSize` 24, min-width 24, horizontal padding `badgePadding` 8, fully
  round (radius 12). Smaller since #87 (was 32).
- Fill `switchNeutral`, digits `surface` color, `fontBadge` 14 bold.
- Placed on the top-right of its host pill, `badgeOffsetTop` 8 above and
  `badgeOffsetRight` 4 outside the corner. A `badgeRing` 3 px ring in the color
  behind it (set by the owner) cuts it out of the outline.
- Shows 1–9, then `9+`. Hidden at 0.
- Appears: scale 0 → 1, `durFast`, `easeEnter`. Count change: 1 → `scaleBadgePop` 1.15
  (`easeEnter`) → 1 (`easeExit`), `durFast` in total. Hiding: scale → 0, `easeExit`.

## Search field — `SearchField.qml`

- A Pill at `searchHeight` 76 (the bar pills' height until #87), radius `radiusPill` (the one exception to the
  inner radius rule), `stroke` 3.
- Lucide `search` at `iconCard` left, `searchPadding` 28 inside the stroke, then
  `searchGap` 16 to the input text (`fontSearch` 22, `text` color).
- Placeholder "Search apps" in `textMuted`. Caret `caretWidth` × `caretHeight`
  (3 × 28), `text`, blinking in `caretBlink` 500 ms steps (a blink is on/off, not an
  animation, so `Easing.Linear` is not involved). Steady under `reducedMotion`.
- Has keyboard focus as soon as it is shown. ↑/↓, Enter and Esc go to the owner
  (the launcher's result list).
- Password variant (Wi-Fi card, #70; Alex approved "SearchField-style"): `lock`
  glyph, typed text shown as dots, placeholder "Password", or the failure ("Wrong
  password") after a failed attempt. In the card body it follows the inner radius
  rule (`radiusCard`, `inCard`); the launcher's field stays the one full pill. ↑/↓
  do nothing in it; Enter joins, Esc closes the field.

## List row — `ListRow.qml`

- Height `rowHeight` 64, padding `rowPadding` 20 inside the stroke, gaps `rowGap` 16.
- Content: icon (`iconRow` 28) · label (`fontLabel`) · optional status text
  (`textMuted`, 15) · optional trailing element (compact switch, lock icon).
- **Normal:** no outline (a transparent `stroke` 3 border keeps the size stable).
- **Selected / keyboard focus / active item:** `outline`, `stroke` 3,
  radius `radiusCard`. No fill.
- Used for: Wi-Fi networks, Bluetooth devices, audio outputs, power actions, launcher
  results.
- Hover on a non-selected row: outline fades in at `opacityHover` 50%, `durFast`.
- **In a list (`RowList.qml`):** rows sit `rowSpacing` 4 apart. Inside a card they
  draw past `cardPadding` to `rowCardInset` 20 from the card's outer edge. A list has
  **one** selection outline: it starts on the active item (connected network,
  active output, Lock), ↑/↓ move it and it slides between rows (`durFast`,
  `easeEnter`). Enter or a click activates a row (Alex, #7).
- A list can open content under one row (`expandedIndex`, `expansion`), `rowSpacing`
  below it; the rows after it move down and the outline follows (the Wi-Fi password
  field, #70).
- The launcher's larger rows (label 20, icon ≈ 32) are settled in the launcher
  issue (#31).

## Notification item — `NotificationItem.qml`

- App glyph (`iconRow` 28) · app name (`fontLabel`, `rowGap` after the glyph) and age
  (`textMuted`, 14, right) on one line · body (`textMuted`, 15,
  `notificationBodyLines` 2, then ellipsis), `notificationLineGap` 4 below.
- Items are separated by a 1 px rule in `outline`, `notificationGap` 16 above and
  below it, full content width. No outline per item. Items start at `cardPadding`
  (they don't draw past it like list rows).
- Dismiss `x` (outline color) on the right, shown on the sheet. In the card the dismiss
  is reached by hover (see cards.md).
- Dismiss `x`: Lucide `x` at `iconRow`, component stroke; on hover in the card it
  fades in (`durFast`) and the age moves left to make room.
- New item: slides in from `notificationSlide` 16 above and fades in, `durNormal`,
  `easeEnter`; its height grows from 0 at the same time, so the others shift down. Dismissed: height collapses, `durFast`, `easeExit`.

## Profile tile — `ProfileTile.qml` (seen in cards.png)

- A three-way choice shown as equal tiles in a grid, gap `tileGap` 8. In a card the
  grid runs to `rowCardInset` 20 from the card's outer edge, like list rows.
- Tile height `tileHeight` 88, radius `radiusCard`. Icon (`iconRow` 28) above a label
  (14), `tileGap` 8 apart, centred in the tile.
- Selected tile: `outline`, `stroke` 3. Others: no outline; hover shows it at
  `opacityHover` 50%, `durFast`, as on list rows (Alex, #7).
- Used for the power profile (Saver / Balanced / Performance).
