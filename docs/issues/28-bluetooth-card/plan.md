# #28 — feat(cards): Bluetooth card

Issue: https://github.com/alexander-friberg/satsuma/issues/28
Branch: `feat/28-bluetooth-card`

## Goal

The Bluetooth card: master switch in the title row; paired and connected devices as
list rows with a fitting glyph and "connected" / "paired"; click connects or
disconnects.

## References

- Design doc §3.3, §3.4; cards.md → Title row, Bluetooth; components-extended.md →
  List row
- Services: `BluetoothState` (#15: `available`, `enabled`, `devices` with `kind`,
  `setEnabled`, `toggle`); card host (#23); Wi-Fi card (#27) for the list pattern
- Tokens used: `cardRowsVisible` (#27), `emptyState*`, `iconEmpty` (#24), row tokens
  (via RowList), `outline`, `textMuted`, `fontLabel`. No new tokens.
- Icons: new Lucide 1.87.0 `mouse`, `laptop` (the vendored release); `headphones`,
  `speaker`, `keyboard`, `smartphone`, `bluetooth`, `bluetooth-off` already bundled.
- Mockups to compare: cards.png (Bluetooth)

## Approach

1. `BluetoothState.glyphOf(kind)`: phone → `smartphone`, computer → `laptop`, other →
   `bluetooth`, the rest by name.
2. `shell/modules/BluetoothCard.qml`: as WifiCard (#27): RowList in a clipped
   Flickable widened by the bleed, at most `cardRowsVisible` rows; status "connected"
   / "paired"; the first connected device selected (RowList has one selection);
   activate → `BluetoothState.toggle`. Off / no adapter / nothing paired: the empty
   state with `bluetooth-off` / `bluetooth`.
3. `CardHost.qml`: `bluetooth` loads it and gets the master switch in the title row.

## New dependencies

None (two more SVGs from the vendored Lucide release).

## Edge cases to test

- Nothing connected: no selection. Two connected: the first is selected.
- Off: "Bluetooth is off"; no adapter: "No Bluetooth adapter"; none paired: "No
  paired devices".

## Open questions

None. Agent decisions: glyph mapping, empty-state texts (as #27, confirmed there).
