# #96 — feat(cards): every card in v2

Issue: https://github.com/alexander-friberg/satsuma/issues/96
Branch: `feat/96-v2-cards`

## Goal

Every card as in v2 spec §7 / v2/cards.png: notifications (with the empty state),
sound, display, Wi-Fi, Bluetooth, power and battery, built from the #95
components. Cards sit 12 above the pills. The Wi-Fi password entry (#70) keeps its
behaviour.

## References

- docs/design/v2/README.md §7, v2/cards.png, v2/context-volume-card.png; cards.md;
  design doc §3.4 (Alex: Q1 keep the `x`, no window controls / hamburger; Q2 warmth
  slider always shown, greyed out while night mode is off, with the hint).
- Tokens: changed `cardOffset` 12, `cardItemGap` 8, `cardSectionGap` 12,
  `cardLabelGap` 4, `cardLineGap` 6, `iconEmpty` 24, `emptyStatePadding` 28,
  `emptyStateGap` 10, `batteryCard` 32 × 16, `batteryCardGap` 12; new
  `batteryCardStroke`, `batteryCardInset`, `batteryCardRadius`, `batteryCardNub*`,
  `cardControlRowHeight` 28, `rowGroupGap` 6; removed `tileHeight`, `tileGap`,
  `notificationClearGap`, `batteryLargeSegments`. All measured on v2/cards.png
  (2×; profiles of the sound, display, battery, power, Wi-Fi, Bluetooth, empty
  cards).
- Mockups to compare: v2/cards.png.

## Approach

1. Tokens (tokens.md ↔ Theme.qml).
2. Components: `BatteryIcon.qml` (v2 glyph, one fill bar; geometry properties so
   #97 can reuse it at the bar's size); RowList model fields `header` (section
   label) and `separatorBefore` (separator between row groups), cursor placed by
   the row's real y, `bottomOf(i)` for scroll heights; Card swaps its trailing item
   cleanly. ProfileTile and SelectOutline removed (no users left). New `Separator.qml`, the one
   separator rule (Card, RowList, card sections).
3. CardHost: titles Sound / Display; trailing items "Clear all" (TextButton, only
   with notifications) and the battery percentage.
4. Bodies: NotificationCard (no bottom button, bell empty state); VolumeCard (check
   on the active output, separator + `OUTPUT`); BrightnessCard (warmth always
   shown, disabled while night mode is off, hint); WifiCard (chips, `KNOWN NETWORK`
   / `OTHER NETWORKS`, lock on secured); BluetoothCard (`DEVICES`, chips); PowerCard
   (separator before Suspend); BatteryCard (glyph + time, `HEALTH` with Meter,
   `POWER MODE` segmented control).
5. Docs: cards.md for v2, components-extended / components / overview / design doc
   §5 mention of the profile tile.
6. Lucide `bell` vendored (1.87.0).

## New dependencies

None (one more vendored Lucide icon).

## Edge cases to test

- Every card opens; reload clean; lint clean.
- Notifications: "Clear all" only with notifications; empty state.
- Display: night mode off → warmth slider greyed out and inert.
- Wi-Fi: none connected → `NETWORKS` header; password field under a row still
  opens, the cursor and the rows below move down.
- Battery: no health → section hidden; no performance profile → two segments.
- Power: keyboard cursor on Lock, ↑/↓ across the separator.

## Open questions

None (Q1, Q2 answered and recorded on the issue).
