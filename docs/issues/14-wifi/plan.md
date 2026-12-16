# #14 — feat(services): Wi-Fi state and networks

Issue: https://github.com/alexander-friberg/satsuma/issues/14
Branch: `feat/14-wifi`

## Goal

`shell/services/Wifi.qml`: a data-only singleton for the Wi-Fi radio, the current
network and signal, the nearby-network list (name, strength, secured, saved), and
connecting to saved or open networks; "unavailable" without Wi-Fi hardware.

## References

- Design doc sections: §3.3 (quick settings: click toggles Wi-Fi, right-click opens
  the card), §4.3.3
- Mockup files: `cards.md` → Wi-Fi (master switch; rows: connected "connected", saved
  "saved", secured shows a lock, signal via the glyph's arcs; click a row to
  connect)
- Tokens used: none (data only)
- Mockups to compare (for `visual-check`): none (the card is #27)

## API checked against the installed Quickshell 0.3.2

`quickshell-network.qmltypes`: `Networking.devices`, `wifiEnabled` (writable),
`wifiHardwareEnabled`; `NetworkDevice` `type` (`DeviceType.Wifi`), `networks`,
`disconnect()`; `WifiDevice.scannerEnabled` (writable); `Network` `name`, `known`,
`connected`, `connect()`; `WifiNetwork` `signalStrength` (0–1), `security`
(`WifiSecurityType`: … `Open`, `Owe`, `Unknown`). Backend: NetworkManager
(installed, running).

## Approach

1. `shell/services/Wifi.qml`: `available` (a Wi-Fi device exists), `enabled`,
   `networks` (`{ name, strength, secured, known, connected }`, connected first, then
   saved, then strength; hidden networks dropped), `current`; `setEnabled`,
   `setScanning` (the card turns scanning on while open: without it only the
   connected network is listed), `connectTo(name)` (saved or open only; false when a
   password would be needed), `disconnect`. Pure `wifiDevice`, `listOf`, `isSecured`
   for tests.
2. Tests (scratchpad, live, read-only; network names replaced by letters in all
   output): state against `nmcli`, scanning on/off, `connectTo` refusals, no-hardware
   and fake lists. The radio isn't toggled (it would drop Alex's connection).

## New dependencies

None. NetworkManager is now "in use" in `docs/dependencies.md`.

## Edge cases to test

- No Wi-Fi hardware / wired only: `available` false, empty list, setters do nothing.
- Radio off: `enabled` false.
- Secured unsaved network: `connectTo` → false (password prompt out of scope, noted).
- Hidden networks: left out.

## Open questions

None blocking. Agent decisions (Alex's standing instruction, 2026-12-16):
1. "Secured" (lock) = everything except Open and OWE (OWE encrypts without a
   password). Unknown counts as secured.
2. Sorting: connected, then saved, then strength.
3. Password prompt for unsaved secured networks: out of scope (the issue says so).
   It needs a mockup or a decision before #27 or a later issue builds one.
4. Not tested live: toggling the radio and connecting (both would interrupt Alex's
   connection). Both are single calls to Quickshell's API.
