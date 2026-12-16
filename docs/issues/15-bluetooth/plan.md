# #15 — feat(services): Bluetooth state and devices

Issue: https://github.com/alexander-friberg/satsuma/issues/15
Branch: `feat/15-bluetooth`

## Goal

`shell/services/BluetoothState.qml`: a data-only singleton for the Bluetooth adapter
(on/off) and its devices (name, kind for the glyph, connected / paired), with
connect / disconnect; "unavailable" without an adapter.

## References

- Design doc sections: §3.3 (quick settings: click toggles Bluetooth, right-click
  opens the card), §4.3.3
- Mockup files: `cards.md` → Bluetooth (master switch; devices as rows with a
  fitting glyph and "connected" / "paired"; click a row to connect / disconnect)
- Tokens used: none (data only)
- Mockups to compare (for `visual-check`): none (the card is #28)

## API checked against the installed Quickshell 0.3.2

`quickshell-bluetooth.qmltypes`: `Bluetooth.defaultAdapter`; `BluetoothAdapter`
`enabled` (writable), `devices`; `BluetoothDevice` `address`, `name`, `icon`
(freedesktop icon name from BlueZ), `connected`, `paired`, `connect()`,
`disconnect()`. Backend: BlueZ (installed, running).

## Approach

1. `shell/services/BluetoothState.qml` (named so it doesn't shadow Quickshell's
   `Bluetooth` singleton): `available`, `enabled`, `devices` (`{ address, name, kind,
   connected, paired }`, paired or connected only, connected first then by name;
   name falls back to the address), `setEnabled`, `toggle(address)`. Pure `kindOf`
   (icon → "headphones", "speaker", "keyboard", "mouse", "phone", "computer",
   "other") and `listOf` for tests. The glyph for each kind is the card's job.
2. Tests (scratchpad, live, read-only; device names not recorded): state against
   `bluetoothctl`, kind mapping, fake lists, `toggle` with an unknown address.

## New dependencies

None. bluez is now "in use" in `docs/dependencies.md`.

## Edge cases to test

- No adapter: `available` false, empty list, setters do nothing.
- Adapter off: `enabled` false.
- A device without a name: shown by address.
- Unknown address: `toggle` does nothing.

## Open questions

None blocking. Agent decisions (Alex's standing instruction, 2026-12-16):
1. The list shows paired or connected devices only; discovering and pairing new
   devices is out of scope (not in the issue or cards.md).
2. Kinds from BlueZ's icon names as above; anything else is "other" (the card
   can show the plain `bluetooth` glyph).
3. Not tested live: toggling the adapter and connecting (Alex's devices; it would
   change his setup). Each is a single call to Quickshell's API.
