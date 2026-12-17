# #30 — feat(cards): battery card

Issue: https://github.com/alexander-friberg/satsuma/issues/30
Branch: `feat/30-battery-card`

## Goal

Clicking the battery in the active bar opens the battery card: charge (glyph,
percentage, time), health (meter, capacity, cycles; hidden when unreported) and the
power profile tiles. No battery: not clickable, no card.

## References

- Design doc §3.3 (Battery); cards.md → Battery card; components-extended.md →
  Slider (read-only meter), Profile tile
- Services: `Battery` (#11: `present`, `level`, `low`, `charging`, `full`,
  `timeToEmpty`, `timeToFull`, `health`, `capacity`, `designCapacity`, `cycles`,
  `profiles`, `profile`, `setProfile`); card host (#23); BatteryGlyph (#18)
- Tokens used: `batteryLargeSegments`, `fontTitle`, `fontLabel`, `fontSmall`, `text`,
  `textMuted`, `iconRow`, `cardSectionGap` / `cardLabelGap` (#25), `tileGap`,
  `rowCardInset`, `cardPadding`, compact slider / tile tokens (via components).
  **New** (measured in cards.png; agent decisions, Alex to confirm): `batteryCard`
  112 × 52, `batteryCardGap` 24, `cardLineGap` 8.
- Mockups to compare: cards.png (Battery)

## Approach

1. Tokens (tokens.md, Theme.qml).
2. `shell/modules/BatteryCard.qml`: charge row (BatteryGlyph at `batteryCard`, 4
   segments; percentage in `fontTitle` with the `zap` bolt while charging; time in
   `textMuted`, pure `timeText`); Health section (label + %, read-only compact
   Slider, Capacity / Charge cycles lines, cycles hidden when unreported, the whole
   section hidden without health data); "Power profile" and a ProfileTile per
   `Battery.profiles`, spread to `rowCardInset`.
3. `CardHost.qml`: title "Battery", body.
4. `ActiveBar.qml`: a MouseArea on the large battery opens / closes the card, only
   when `Battery.present` (this also stops a click there from closing the overlay,
   the #20 note).

## New dependencies

None.

## Edge cases to test

- Charging (bolt, "to full"), full ("Fully charged"), unknown time (line hidden).
- Cycles unreported → row hidden; health unreported → section hidden.
- Two profiles only (no performance): two tiles share the width.
- No battery: the battery isn't clickable (glyph hidden already, #20).

## Open questions

None. Agent decisions above.
