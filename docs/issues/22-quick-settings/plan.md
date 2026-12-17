# #22 — feat(bar): quick-settings pill

Issue: https://github.com/alexander-friberg/satsuma/issues/22
Branch: `feat/22-quick-settings`

## Goal

The active bar's quick-settings pill works: click toggles Bluetooth / Wi-Fi / mute /
night mode, scroll on volume / brightness steps ±5%, right-click asks for that icon's
card, and the icons show the state.

## References

- Design doc §3.3 (Quick settings); bar-active.md → Interactions
- Services (#12–#15): `Audio` (`toggleMute`, `setVolume`, `muted`, `volume`),
  `Brightness` (`toggleNightMode`, `setLevel`, `nightMode`, `level`; both setters
  clamp), `BluetoothState` (`setEnabled`, `enabled`), `Wifi` (`setEnabled`, `enabled`)
- Tokens used: `iconBar`, `scrollStep`, `pillWideWidth` (via Pill), `outlineInBar`
  (`onScrim`). No new tokens.
- Icons: new Lucide 1.87.0 (the vendored release) `bluetooth-off`, `volume-x` for the
  off / muted states (agent decision; bar-active.md only says the volume icon "shows
  muted state"); `wifi-off`, `moon` already bundled.
- Mockups to compare: bar-active.png (pill)

## Approach

1. `Pill.qml`: expose `pointerX` (the pill's MouseArea x) so content can split the
   pill into parts; behaviour unchanged.
2. `shell/modules/QuickSettings.qml`: a wide `Pill` (`onScrim`) with the four icons in
   quarters; `kindAt(pointerX)` picks the quarter. Click → toggle; wheel → ±`scrollStep`
   per 120-unit notch, smaller deltas add up (as Slider / WorkspaceDots); right-click →
   `openCard(kind)` signal, not connected yet (cards: #25–#28).
3. `ActiveBar.qml` uses `QuickSettings`; tokens.md icon list gets the two names.

## New dependencies

None (two more SVGs from the already vendored Lucide release).

## Edge cases to test

- Icons follow the services (muted now → `volume-x`).
- Scroll on Bluetooth / Wi-Fi does nothing; volume clamps at 0 / 1, brightness at
  `brightnessMin` / 1 (service setters).
- No Bluetooth adapter / Wi-Fi device: `bluetooth-off` / `wifi-off`, click is a no-op
  in the service.

## Open questions

None.
