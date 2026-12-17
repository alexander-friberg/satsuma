# #25 — feat(cards): volume card

Issue: https://github.com/alexander-friberg/satsuma/issues/25
Branch: `feat/25-volume-card`

## Goal

The volume card's body: compact slider with the value, "Mute" row with a compact
switch, "Output" and the outputs as list rows (active selected, click to switch).

## References

- Design doc §3.3, §3.4; cards.md → Volume; context-volume-card.md;
  components-extended.md → Slider, List row; components.md → Switch
- Services: `Audio` (#12: `volume`, `muted`, `ready`, `outputs`, `setVolume`,
  `toggleMute`, `setOutput`); card host (#23)
- Tokens used: `cardWidth`, `cardPadding`, `fontLabel`, `fontSmall`, `text`,
  `textMuted`, compact slider / switch / row tokens (via components).
  **New** (measured in cards.png; agent decisions, Alex to confirm), shared by the
  card bodies to come: `cardItemGap` 20, `cardSectionGap` 24, `cardLabelGap` 12.
- Mockups to compare: cards.png (Volume), context-volume-card.png

## Approach

1. Tokens (tokens.md, Theme.qml).
2. `shell/modules/VolumeCard.qml`: Column at `cardItemGap`: Slider (compact, icon
   `volume-2` / `volume-x` when muted, value shown) → `Audio.setVolume`; "Mute" row
   with a compact Switch, checked = muted (so unmuted is OFF = red, as in the mockup)
   → `Audio.toggleMute`; "Output" (`fontSmall`, `textMuted`) `cardSectionGap` above,
   `cardLabelGap` below, then a RowList of outputs (glyph `headphones` when the name
   says so, else `speaker`; status "active"), selection on the active one, activate →
   `Audio.setOutput`.
3. `CardHost.qml`: the `volume` kind loads it.

## New dependencies

None.

## Edge cases to test

- Muted: switch on, slider glyph `volume-x`.
- One output only; no outputs (the Output section hides); Pipewire not ready (slider
  and switch disabled).
- Long output names elide in the row.

## Open questions

None. Agent decisions above.
