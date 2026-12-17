# #70 — feat(cards): Wi-Fi password entry for new networks

Issue: https://github.com/alexander-friberg/satsuma/issues/70
Branch: `feat/70-wifi-password`

## Goal

Join a secured network that isn't saved from the Wi-Fi card: its row opens a
password field, Enter connects, a wrong password is reported and can be retried.

## References

- Alex on #70 (in chat, recorded on the issue): Q1 ok (the row expands in place with
  a SearchField-style input: lock, "Password", dots, caret; Enter connects;
  "connecting…"), Q2 ok (field stays open, cleared, placeholder "Wrong password").
- cards.md → Wi-Fi; components-extended.md → Search field, List row; #27
- Quickshell.Networking: `WifiNetwork.connectWithPsk(psk)`,
  `connectionFailed(ConnectionFailReason)` (from its qmltypes); NetworkManager saves
  the connection on success.
- Tokens used: search-field tokens (via SearchField), `rowSpacing`. No new tokens.
- Mockups: none for the field (Q1); compare with cards.png (Wi-Fi) and
  context-launcher.png (search field).

## Approach

1. `SearchField`: `icon` (default `search`) and `password` (echo as dots).
2. `RowList`: `expandedIndex` + `expansion` (a Component shown under that row, rows
   below move down, the selection outline follows).
3. `Wifi`: `connectWithPassword(name, psk)`, `joining`, `joinFailed`, `joinFailure`
   (pure `failureText(reason)`: network lost / couldn't connect / wrong password);
   an Instantiator of Connections watches every network's `connectionFailed`.
4. `WifiCard`: a click on a secured, unsaved row toggles `asking`; the field opens
   under it, focused; Enter → `connectWithPassword`; status "connecting…" while
   joining; a failure clears the field and shows the reason as the placeholder; Esc
   closes the field (not the card); connecting closes it.

## New dependencies

None.

## Edge cases to test

- Field opens / closes under the right row; the selection outline stays right.
- Field under the last visible row (more than `cardRowsVisible` networks): the list
  scrolls it into view.
- Wrong password: placeholder shows it, text cleared, retry works.
- Success: the field closes, the row shows "connected" and then "saved" later.

## Open questions

None (Q1/Q2 answered).
