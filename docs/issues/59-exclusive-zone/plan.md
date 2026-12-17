# #59 — feat(bar): bar surfaces reserve their space (exclusive zone)

Issue: https://github.com/alexander-friberg/satsuma/issues/59
Branch: `feat/59-exclusive-zone`

## Goal

Windows keep clear of the workspace dots and the compact status through a layer-shell
exclusive zone, with `gapsOut` 16 on top of it (Alex's decision on #9, design doc §3.2).

## References

- Design doc §3.2; bar-inactive.md (window frame); #9 / §6 Q8
- Tokens used: `marginTop`, `dotSize`, `statusBottom`, `batterySmallHeight`,
  `gapsOut` (Hyprland, #9). No new tokens.
- Mockups to compare: bar-inactive.png

## Approach

1. `Bar.qml`: `satsuma-dots` → `ExclusionMode.Auto` (its height is exactly
   `marginTop` + `dotSize` = 62). `satsuma-bar` → `ExclusionMode.Normal` with
   `exclusiveZone` = `statusBottom` + `batterySmallHeight` (62): the surface is taller
   (the arc peek), and the peek may overlap the window frame as in the mockup.
2. bar-inactive.md lines on the frame: exclusive zone instead of `gaps_out`.

## New dependencies

None.

## Edge cases to test

- Reserved space while the shell runs; released when it stops.
- Scale 1.6: Hyprland reserves the logical equivalent (62 physical).
- Other monitors: the dots surface exists on every monitor, so each reserves its top;
  the bottom surface too (compact status everywhere).

## Open questions

None. Agent decision: the bottom zone covers the compact status only, not the arc
peek (the issue's numbers).
