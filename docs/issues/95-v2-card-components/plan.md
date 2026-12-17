# #95 — feat(components): v2 card components

Issue: https://github.com/alexander-friberg/satsuma/issues/95
Branch: `feat/95-v2-card-components`

## Goal

The card parts of v2 spec §6, replacing their v1 counterparts in
`shell/components/`. Card layouts (titles, sections, trailing elements) are #96, so
cards look half-way until then.

## References

- docs/design/v2/README.md §6, card-components.png; design doc §1, §3.4 (Alex: keep
  the close `x`, drop window controls and the hamburger).
- Tokens: the v2 tokens from #94, plus the new *v2 card components* table in
  tokens.md; changed v1 tokens (`cardWidth` 320, `cardPadding` 16, `radiusCard` 16,
  `cardDividerGap` 10, `cardControlGap` 8, `rowHeight` 32, `rowPadding` 8,
  `rowGap` 10, `rowSpacing` 2, `rowCardInset` 8, `iconRow` 14, `searchHeight` 44,
  `searchPadding` 16, `searchGap` 10, `caret` 2 × 20, `sliderValueWidth` 34,
  `sliderGap` 8); removed the v1 switch geometry, slider insets, `divider`,
  `switchOn`(+rings), `notificationGap`, `fontSearch`, `iconCard`, `scaleToggle`.
- Mockups: card-components.png, cards.png.

## Approach

1. Card: glass + hairline + `shadowCard` (RectangularShadow), radius 16, title
   14 / 600, separator; title row = title · `trailingItem` · toggle (toggle cards) ·
   close `x`. Window controls, hamburger and minimize removed.
2. Toggle.qml replaces Switch.qml (30 × 18, knob, OutBack travel).
3. Slider → capsule slider (icon inside the fill in `onFill`, value column); new
   Meter.qml.
4. ListRow: fills instead of outlines, icon chip (IconChip.qml), check; RowList: the
   keyboard cursor is a sliding fill shown while the list has focus
   (`cursorVisible`), model fields `chip`, `active`, `checked`.
5. NotificationItem → tile; IconButton → the close `x` only; SearchField → v2 pill.
6. New TextButton.qml, SegmentedControl.qml, SectionLabel.qml.
7. Modules only as far as the API changes need: `compact` removed from sliders and
   toggles, `Switch` → `Toggle`, the launcher list's `cursorVisible`.
8. Lucide `check` vendored (1.87.0, as the rest).
9. components.md / components-extended.md point to the spec for the v2 parts.

## New dependencies

None (one more vendored Lucide icon).

## Edge cases to test

- Every card opens and renders with the new parts; the shell reloads without
  errors; lint clean.
- Power card: the cursor shows on Lock (focused list); Volume / Wi-Fi: no cursor
  (not focused); launcher: cursor shown while the search field has focus.
- Disabled toggle / slider at `opacityDisabled`.

## Open questions

None.
