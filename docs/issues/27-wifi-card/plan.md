# #27 — feat(cards): Wi-Fi card

Issue: https://github.com/alexander-friberg/satsuma/issues/27
Branch: `feat/27-wifi-card`

## Goal

The Wi-Fi card: master switch in the title row; networks as list rows with a
strength glyph, "connected" / "saved", a lock on secured ones; click connects.

## References

- Design doc §3.3, §3.4; cards.md → Title row, Wi-Fi; components-extended.md → List
  row; components.md → Switch
- Services: `Wifi` (#14: `available`, `enabled`, `networks`, `setEnabled`,
  `setScanning`, `connectTo`); card host (#23); empty state tokens (#24)
- Tokens used: `cardWidth`, `cardPadding`, row tokens (via RowList), `emptyState*`,
  `iconEmpty`, `outline`, `textMuted`, `fontLabel`.
  **New** (agent decision, Alex to confirm): `cardRowsVisible` 6, rows before a card
  list scrolls (cards.md gives no limit; Alex's area shows 9 networks).
- Mockups to compare: cards.png (Wi-Fi)

## Approach

1. `Wifi.strengthGlyph(strength)` in the service (the mapping CompactStatus already
   used, #18), shared by CompactStatus and the card.
2. `shell/modules/WifiCard.qml`: RowList of `Wifi.networks` (glyph by strength;
   status "connected" / "saved"; `lock` on secured networks that aren't saved, as
   in the mockup), selection on the connected one, activate → `Wifi.connectTo`, in a
   clipped Flickable at most `cardRowsVisible` rows high (widened by the rows' bleed).
   Scanning on while the card exists. Radio off / no device / nothing in range: the
   empty state of #24 with `wifi-off` / `wifi-zero` and "Wi-Fi is off" / "No Wi-Fi
   device" / "No networks found".
3. `CardHost.qml`: `wifi` loads it; its title row shows the master switch
   (`titleControl: "switch"`, checked = `Wifi.enabled`, toggled → `setEnabled`).

## New dependencies

None.

## Edge cases to test

- Many networks (9 here): 6 rows, then scroll.
- Radio off: the empty state (issue: "describe the choice"): chosen over a hidden
  list so the card keeps its size and says why it's empty.
- A secured network that isn't saved: click does nothing (no password entry yet).

## Open questions

None. Agent decisions above.
