# #109 — feat(hypr): window rounding 10, overlay on SUPER+Tab, SUPER+T terminal

Issue: https://github.com/alexander-friberg/satsuma/issues/109
Branch: `feat/109-hypr-rounding-keys`

## Goal

Make Alex's hand edits to `hypr/satsuma.lua` real: window rounding 10, the overlay on
SUPER+Tab, and SUPER+T opening `kitty herdr`. Every doc that names these values
changes with them.

## References

- Design doc sections: §3.2 window frame, §4.4 Shell ↔ Hyprland, §4.5 Hyprland
  values, §6 Q4 (rounding on every window)
- Mockup files: `docs/design/bar-inactive.md` (frame description)
- Tokens used: `radiusFrame` 56 → 10 (Alex); `radiusFramePower` 4 unchanged
- Mockups to compare: none. v2 doesn't draw the window frame (v2/README.md), and the
  value is Alex's own, set by eye.

## Approach

1. `hypr/satsuma.lua`: `T.radiusFrame` 10; SUPER+Tab → `toggleOverlay`; SUPER+T →
   `kitty herdr` (Alex's edits as written, plus `#109` comments); put back the `── … ──`
   rule on the Tokens header that the hand edit removed (all other headers keep it).
2. `docs/design/tokens.md`: `radiusFrame` 10, plus the scale-1.6 example (35 → 6).
3. `shell/theme/Theme.qml`: mirror `radiusFrame` 10.
4. `satsuma-design.md` §3.2, §4.4, §4.5, §6 Q4; `docs/design/bar-inactive.md`;
   `docs/switch-over.md`; the `hyprland-lua` skill's token table.
5. `docs/dependencies.md`: a row for `herdr`.
6. `luac -p`; `hyprctl reload` + `configerrors` + `getoption decoration:rounding`
   (reload needs Alex's OK; see devlog).

## New dependencies

`herdr`: Alex's own install in `~/.local/bin`, not a system package (dependencies.md).

## Edge cases to test

- Lua syntax (`luac -p`), no config errors after reload.
- SUPER+T and SUPER+Tab don't clash with Alex's binds (checked: SUPER+SHIFT+T,
  SUPER+ALT+T and ALT+Tab are separate keys).
- Binds are still only set while Noctalia's binds aren't loaded.
- Scale 1.6: rounding 10 / 1.6 → 6.

## Open questions

None. Alex decided all three in the hand edit and chose "make them real changes".
