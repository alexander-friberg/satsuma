# #123 — fix(bar): centre the compact status between the window frame and the screen edge

Issue: https://github.com/alexander-friberg/satsuma/issues/123
Branch: `fix/123-centre-compact-status`

## Goal

The inactive clock, battery and Wi-Fi sit vertically in the middle of the strip between
the window frame and the screen bottom (Alex). Their distance from the left stays.

## References

- Design doc sections: §3.2 window frame, §3.3 bar modules
- Mockup files: `docs/design/bar-inactive.md` (compact status)
- Tokens used: `reservedBottom`, `gapsOut`, `statusBottom`, `statusHeight` (none new)
- Mockups to compare: none; Alex's request replaces the mockup's height

## Approach

1. `BarScene.qml`: `compactY` = (`reservedBottom` + `frameGap`) / 2 above the bottom;
   `lineY` (the active pills) keeps the old line.
2. `Bar.qml` passes `frameGap`: `gapsOut` / monitor scale, rounded like `px()` in
   `hypr/satsuma.lua`; `Workspaces.scaleOf(screen)` gives the scale.
3. Docs: bar-inactive.md, tokens.md.

## New dependencies

None.

## Edge cases to test

- The active pills, the window frame and the reserved strip don't move.
- Opening and closing the active state: the clock animates from and to the new line.
- Scale not known yet: 1, corrected when the monitor data arrives.

## Open questions

None.
