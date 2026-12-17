# components-extended.png — second component sheet

![components-extended](components-extended.png)

Base components added after the first sheet ([components.md](components.md)). Same
rules: each maps to one reusable QML component in `shell/components/`, and every
value comes from [tokens.md](tokens.md).

> **v2 (#95).** These parts are now v2: see the
> [v2 spec §6](v2/README.md#6-card-components--card-componentspng) and tokens.md →
> *v2 card components*. Slider (capsule slider; the read-only meter is `Meter.qml`),
> Search field, List row (with `IconChip.qml` and a check) and Notification item
> (a tile) follow v2; new are `TextButton.qml`, `SegmentedControl.qml`,
> `SectionLabel.qml`. The **inner radius rule** below is v1: v2 gives each part its
> own radius. Badge stays v1 until #98; Profile tile until #96 replaces it with the
> segmented control.

> **Inner radius rule (v1).** Shapes *inside a card* (rows, sliders, buttons, tiles) use
> `radiusCard` (20), not `radiusPill`. On a 38-tall element this still looks fully
> round; on 64-tall rows and 88-tall tiles it gives rounded rectangles that echo the
> card. Exception: the launcher's search field stays a full pill. Elements in the bar
> itself keep `radiusPill`. Switches are always circles.

---

## Slider — `Slider.qml` (v2 capsule slider, #95)

- Track `sliderHeight` 26, fully round, `fillControl`; fill `sliderFill` (white
  .88) from the left, fully round, no inset.
- Icon (`iconSlider` 14, `onFill`) inside the fill, `sliderIconInset` 8 from its
  left end. Value `NN%` right of the track: `fontBody` 12, `textSecondary`,
  right-aligned in `sliderValueWidth` 34, `sliderGap` 8 after the track.
- Drag, click or scroll to change. Scroll steps `scrollStep` (5%). The fill follows
  with `durFast`, `easeExit` (no overshoot past the real value). Fill length is
  linear in the value; while the value is above 0 it is never shorter than a circle
  (a dot), at 0 there is no fill.
- `readOnly`: same look, no input (battery health until #96 moves it to Meter).

## Meter — `Meter.qml` (v2, #95)

Read-only level: `meterHeight` 4, fully round, track `fillControl`, fill `meterFill`
(white .85), `durFast` / `easeExit` on change. Battery health (#96).

## Segmented control, text button, icon chip, section label (v2, #95)

`SegmentedControl.qml`, `TextButton.qml`, `IconChip.qml`, `SectionLabel.qml`: see the
[v2 spec §6](v2/README.md) and tokens.md → *v2 card components*. The segmented
control's plate slides between segments, `durFast`, `easeEnter`; text buttons and
rows brighten on hover / press with `easeEnter` and dim back with `easeExit`.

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

## Search field — `SearchField.qml` (v2, #95)

- Height `searchHeight` 44, fully round, fill `fillHover`, 1 px `glassBorder`.
- Lucide `search` at `iconSearch` 18 in `iconMuted`, `searchPadding` 16 from the
  edge, then `searchGap` 10 to the input (`fontInput` 18, `textPrimary`).
- Placeholder in `textTertiary`. Caret `caretWidth` × `caretHeight` (2 × 20),
  `textPrimary`, blinking in `caretBlink` 500 ms steps (a blink is on/off, not an
  animation, so `Easing.Linear` is not involved). Steady under `reducedMotion`.
- Has keyboard focus as soon as it is shown. ↑/↓, Enter and Esc go to the owner
  (the launcher's result list).
- Password variant (Wi-Fi card, #70): `lock` glyph, typed text shown as dots,
  placeholder "Password", or the failure ("Wrong password") after a failed attempt.
  In a card body (`inCard`) its radius is `radiusRow`; the launcher's field stays
  the full pill. ↑/↓ do nothing in it; Enter joins, Esc closes the field.

## List row — `ListRow.qml` (v2, #95)

- Height `rowHeight` 32, padding `rowPadding` 8, items `rowGap` 10 apart, radius
  `radiusRow` 8.
- Content: icon (plain at `iconRow` 14 in `textPrimary`, or in an `IconChip` 24 for
  networks and devices, green while `chipActive`) · label (`fontRow` 13,
  `textPrimary`) · optional status (`fontBody` 12, `textSecondary`) · optional
  trailing element (a toggle, a lock in `textTertiary`) · optional check (`checked`,
  Lucide `check` 14, the selected choice).
- No outlines. Hover `fillHover`, pressed `fillControl`, `durFast`.
- Used for: Wi-Fi networks, Bluetooth devices, audio outputs, power actions, launcher
  results.
- **In a list (`RowList.qml`):** rows sit `rowSpacing` 2 apart. Inside a card they
  draw past `cardPadding` to `rowCardInset` 8 from the card's edge. A list has
  **one** keyboard cursor, a `fillControl` plate on `currentIndex`: ↑/↓ move it and
  it slides between rows (`durFast`, `easeEnter`). It shows only while
  `cursorVisible`, by default while the list has keyboard focus (Power's Lock);
  which item is active is shown by the chip or check (agent decision #95). Enter or
  a click activates a row.
- A list can open content under one row (`expandedIndex`, `expansion`), `rowSpacing`
  below it; the rows after it move down and the cursor follows (the Wi-Fi password
  field, #70).
- The launcher's rows (40 high, app chips) are #99.

## Notification tile — `NotificationItem.qml` (v2, #95)

- A `fillTile` plate, radius `radiusTile` 12, padding `tilePaddingV` 10 ×
  `tilePaddingH` 12; tiles `notificationTileGap` 6 apart, no rules between them.
- App chip `appChipSize` 28 (radius `radiusChip` 7, `fillControl`) with the glyph
  at `iconAppChip` 16 · app name (`fontRow` 13 / `fontWeightSemiBold`, `rowGap`
  after the chip) and age (`fontCaption` 11, `textTertiary`, right) on one line ·
  body (`fontBody` 12, `textSecondary`, `notificationBodyLines` 2, then ellipsis),
  `notificationLineGap` 4 below.
- Dismiss `x` (`iconClose` 14, `textSecondary`) fades in on hover (`durFast`) and
  the age moves left to make room.
- New tile: slides in from `notificationSlide` 16 above and fades in, `durNormal`,
  `easeEnter`; its height grows from 0 at the same time, so the others shift down.
  Dismissed: height collapses, `durFast`, `easeExit`.

## Profile tile — `ProfileTile.qml` (seen in cards.png)

- A three-way choice shown as equal tiles in a grid, gap `tileGap` 8. In a card the
  grid runs to `rowCardInset` 20 from the card's outer edge, like list rows.
- Tile height `tileHeight` 88, radius `radiusCard`. Icon (`iconRow` 28) above a label
  (14), `tileGap` 8 apart, centred in the tile.
- Selected tile: `outline`, `stroke` 3. Others: no outline; hover shows it at
  `opacityHover` 50%, `durFast`, as on list rows (Alex, #7).
- Used for the power profile (Saver / Balanced / Performance).
