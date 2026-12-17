# #113 — feat(shell): follow Hyprland's monitor scale

Issue: https://github.com/alexander-friberg/satsuma/issues/113
Branch: `feat/113-follow-monitor-scale`

## Goal

The shell is bigger: it follows Hyprland's monitor scale like every other app,
instead of cancelling it (Alex: "follow Hyprland"). One design px is one logical px.

## References

- Design doc sections: §1.5 design tokens (the rule changes), §4.5 Hyprland values
- Mockup files: none change; tokens.md and v2/README.md state the px rule
- Tokens used: none change
- Mockups to compare: no new mockup. Check that the bar, active state, launcher and a
  card still fit the screen at 1200 × 675 logical (1920 × 1080 at 1.6).

## Approach

1. `scripts/run-shell.sh`: start `qs` with `QT_SCALE_FACTOR` removed (`env -u`), no
   longer `1 / scale`. The `hyprctl` and `jq` lookups go.
2. Design doc §1.5 and §4.5; tokens.md header; v2/README.md; the quickshell-qml skill;
   the frame comment in `hypr/satsuma.lua`.
3. The Hyprland window frame (`px()`, #62) is unchanged: Alex tuned it as it is (#109).
4. Restart the shell (Alex's OK), then region captures of the inactive bar, active
   state, launcher and Wi-Fi card.

## New dependencies

None (`run-shell.sh` no longer needs `jq`/`hyprctl`; both stay in use elsewhere).

## Edge cases to test

- Session `QT_SCALE_FACTOR` (1.20) must not reach the shell.
- Everything fits on a 1200 × 675 logical screen: pills at both edges, the arc, a
  tall card (Wi-Fi with many networks), the launcher.
- Scale changes at runtime: Hyprland rescales the surfaces; no script value to go
  stale any more.

## Open questions

None. Alex chose "follow Hyprland". Keeping the frame in physical px is an agent
decision (devlog).
