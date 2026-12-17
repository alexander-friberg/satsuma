# #29 — feat(cards): power card

Issue: https://github.com/alexander-friberg/satsuma/issues/29
Branch: `feat/29-power-card`

## Goal

The power pill opens the power card: Lock, Log out, Suspend, Reboot, Shut down as
list rows. Each acts at once on click or Enter, with no confirmation. Keyboard focus
starts on Lock.

## References

- Design doc §3.3 (Power), §4.3.4 (settings in Config); cards.md → Power;
  components-extended.md → List row
- Card host (#23), RowList (#7)
- Tokens used: row tokens (via RowList), `cardWidth`, `cardPadding`. No new tokens.
- Mockups to compare: cards.png (Power)

## Approach

1. `Config.qml`: `lockCommand` (`loginctl lock-session`: whatever locker listens),
   `logoutCommand` (`hyprctl eval "hl.dispatch(hl.dsp.exit())"`, the Lua-config form),
   `suspendCommand`, `rebootCommand`, `shutdownCommand` (`systemctl …`).
2. `shell/services/Power.qml`: `actions` (label, icon, in card order), pure
   `commandOf(action)`, `run(action)` → `Quickshell.execDetached`, logs the command;
   `SATSUMA_POWER_DRY_RUN=1` only logs.
3. `shell/modules/PowerCard.qml`: RowList of the actions, `focus: true`,
   `currentIndex` 0 (Lock); activate → close the card, then `Power.run`.
4. `CardHost.qml`: title "Power", body; the card content sits in a FocusScope and a
   focused Loader so a body can hold the keyboard while Esc still closes the card.
5. `ActiveBar.qml`: power pill click opens / closes the card above it.

## New dependencies

None.

## Edge cases to test

- The command each action maps to (never run: Alex's session is live).
- Keyboard: focus on Lock; ↑/↓ move; Enter acts; Esc closes the card.

## Open questions

None blocking. For Alex in the PR: once Noctalia goes (#32), nothing answers
`loginctl lock-session` (no hyprlock / swaylock installed; Noctalia locks today).
