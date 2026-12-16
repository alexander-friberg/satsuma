# #7 — feat(components): ListRow and ProfileTile

Issue: https://github.com/alexander-friberg/satsuma/issues/7
Branch: `feat/7-listrow-profiletile`

## Goal

`shell/components/ListRow.qml` (64-tall row: icon · label · optional status ·
optional trailing item, selected / hover outline), `RowList.qml` (a column of rows
with keyboard selection, ↑/↓), and `ProfileTile.qml` (88-tall icon-over-label tile,
selected outline) for the three-way power-profile grid.

## References

- Design doc sections: §1.1 (inner radius rule), §1.2, §1.3, §1.4, §3.4, §3.5,
  §4.3.1–2
- Mockup files: `components-extended.md` → List row, Profile tile; `cards.md`
  (Volume outputs, Power, Wi-Fi, Bluetooth, Battery → power profile);
  `context-launcher.md` (result rows, moving selection outline)
- Tokens used: `outline`, `outlineInBar`, `stroke`, `radiusCard`, `rowHeight`,
  `tileHeight`, `iconRow`, `fontFamily`, `fontLabel`, `fontSmall`, `fontTiny`,
  `fontWeight`, `text`, `textMuted`, `cardPadding`, `durFast`, `easeEnter`,
  `overshoot`, `easeExit`, `opacityDisabled`, `icon()`. Added for this issue (Alex, Q1):
  `rowPadding` 20, `rowGap` 16, `rowSpacing` 4, `rowCardInset` 20, `tileGap` 8,
  `opacityHover` 0.5.
- Mockups to compare (for `visual-check`): `components-extended.png` (List row),
  `cards.png` (Power, Wi-Fi, Bluetooth, Volume rows; Battery power-profile tiles)

## Measurements (python3 + PIL, per pixel; for the reviewer to re-check)

`cards.png` (the cards that use rows):
- Row outline 64 tall, stroke 5, radius 20. Rows span 100–463 in the Wi-Fi card
  (card 80–483): **20 from the card's outer edge** on both sides (364 wide), as
  noted in #5. Same in Power, Bluetooth, Volume.
- Icon (28 box) centre 38.5 from the row's outer left edge → icon box starts
  24.5 from the outer edge = **≈ 20 inside the stroke**. Status / lock right edge
  ≈ 21 inside the right stroke → **20** right padding.
- Icon box → label: 16.5 (Wi-Fi), 18.5 (Power; minus ≈ 2 glyph bearing) → **16**
  (components-extended.md says 14–16).
- Row pitch **68** in Power (217 → 284.5 → 352.5 → 420.5 → 489), Wi-Fi, Bluetooth,
  and the launcher: rows 64 + **4** apart.
- Label cap height 13 → `fontLabel` 18; status 11 → `fontSmall` 15.
- Power-profile tiles: 116 × 88 each, stroke 5, gap **8**, three of them spanning
  1456–1819 (card 1436–1839), i.e. the tiles also run to 20 from the card edge.
  Icon box 28, label `fontTiny` 14 (cap 10), icon ↔ label text box ≈ 8, the pair
  centred in the tile.

`components-extended.png`: row 512 × 64, icon box 24 inside the stroke, label 20
after the icon, trailing compact switch drawn at 34 (not `switchCompactSize` 44):
the trailing item belongs to the owner, so ListRow doesn't size it.

`context-launcher.png`: rows 600 × 64, 20 from the card edge, pitch 68, but a
larger label (cap 15 → ≈ 20 px, the md says 20) and icon (≈ 32). See Q4.

## Approach

1. Tokens, committed together with this plan (one review): the six tokens in
   `tokens.md` + `Theme.qml`; `components-extended.md` updated (padding is inside
   the stroke, row spacing, card inset, tile gap, list selection, tile hover).
2. `components/SelectOutline.qml` (built for this issue, shared by ListRow,
   RowList and ProfileTile so the states live in one place): the outline
   `Rectangle` with `selected` / `hovered` / `showSelected` / `onScrim`; selected
   1, hovered `opacityHover`, else 0; four Transitions (fade in `easeEnter`, fade
   out `easeExit`).
3. `components/ListRow.qml`:
   - `implicitHeight: rowHeight`; outline `Rectangle` (no fill, `stroke`,
     `radiusCard`, `outline` / `onScrim` → `outlineInBar`) whose **opacity** is the
     state: selected 1, hovered 0.5 (`opacityHover`), normal 0. The border is
     always there, so the size never changes ("transparent 5 px border").
   - Row content (Row, `rowGap`): `Icon` (`iconRow`, `icon` name), label (`text`,
     `fontLabel`, elides), filler, `status` (`textMuted`, `fontSmall`, hidden when
     empty), `trailing` (an optional `Item` the owner gives: compact switch, lock
     icon), all vertically centred, padded `rowPadding` inside the stroke.
   - Controlled: `selected` comes from the owner; a click emits `clicked()`.
     Hover only shows the 50% outline.
   - Motion: State + one Transition per direction (handoff rule, no conditional
     easing): outline appearing / growing in opacity → `easeEnter`, fading →
     `easeExit`, both `durFast`.
   - Disabled: content at `opacityDisabled`, outline unchanged.
   - `bleed` helper: inside a Card body a row sits at `cardPadding`; RowList (and a
     standalone row via `inCard: true`) widens itself by
     `cardPadding − rowCardInset` (12) on each side, so the outline lands 20 from
     the card edge. Card stays unchanged (decided in #5).
4. `components/RowList.qml`: a Column of ListRows from a `model`, an array of
   `{ icon, label, status, trailingIcon }` (`trailingIcon`, e.g. the Wi-Fi lock, is
   drawn in `textMuted` as in cards.png), spacing `rowSpacing`, with
   `currentIndex` (the keyboard selection) and focus handling: ↑/↓ move it
   (clamped, no wrap), Enter / click emit `activated(index)`. One selection outline
   per list (Q2 (a)): it sits on `currentIndex` and slides between rows (`durFast`,
   `easeEnter`, as context-launcher.md describes); the rows inside a RowList never
   draw their own selected outline, only the 50% hover. The owner sets the start
   index (active output, connected network, Lock).
   Exposes `moveUp()` / `moveDown()` / `activate()` so the test harness can drive
   it without real key events.
5. `components/ProfileTile.qml`: `implicitHeight: tileHeight`; same outline
   Rectangle and opacity states as ListRow, including the 50% hover (Q3); Icon (`iconRow`) over label (`fontTiny`,
   `text`), `tileGap` between them, centred. `selected` in, `clicked()` out.
   Laid out by the owner in a Row with `tileGap` spacing, shifted by
   `cardPadding − rowCardInset` (Battery card, #30). `implicitWidth` is a third of
   the card width minus 2 × `rowCardInset` and 2 × `tileGap` (116).
6. Preview in the scratchpad (layer-shell `satsuma-preview` window, a Card with a
   Power-style RowList, a Wi-Fi-style list with status + lock, and three tiles),
   visual check vs `cards.png` and `components-extended.png`; headless tests:
   ↑/↓ clamping, `activated` counts, hover / select opacity values over time
   (opacity clamps at 1, so `easeEnter` shows no overshoot there; the sliding
   outline's position is where OutBack is checked), `reducedMotion` (copied config).
7. qmllint (Qt 6) on every changed file; devlog entries for the visual check and
   the tests.

## New dependencies

None.

## Edge cases to test

- Empty list (no rows, `currentIndex` −1, ↑/↓ do nothing); one row; many rows.
- Long label + status + trailing: the label elides, the status never overlaps.
- No status / no trailing / no icon.
- Selected and hovered at once (selected wins, no 50% flicker).
- Selection moving while a row is hovered.
- `reducedMotion`: outline changes jump.
- Monitor scale 1.6; `onScrim`.
- DoD data edge cases (battery, network, monitors, notifications) N/A for base
  components; the cards using them test those.

## Open questions

None. Answered by Alex in chat on 2026-12-16 (quoted on the issue):

1. Yes to all six tokens: `rowPadding` 20 (inside the stroke), `rowGap` 16,
   `rowSpacing` 4, `rowCardInset` 20, `tileGap` 8, `opacityHover` 0.5.
2. (a): one outline per list on `currentIndex`, sliding between rows; the owner
   starts it on the active item, ↑/↓ moves it.
3. Profile tiles get the same 50% hover outline as rows.
4. ListRow uses `fontLabel` / `iconRow`; the launcher's larger rows are settled in
   #31.
