# #83 — fix(overlay): blur the whole screen in the active state

Issue: https://github.com/alexander-friberg/satsuma/issues/83
Branch: `fix/83-active-blur`

## Goal

In the active state the whole screen is dimmed and blurred behind the shell; only
the shell's elements (bar, arc, cards, workspace dots) stay sharp (Alex, #83).

## References

- bar-active.md → Background; hypr/satsuma.lua (overlay layer rule: blur,
  ignore_alpha 0); #9, #20 (blur), #59 (bar surfaces reserve their space)
- Tokens used: `marginTop`, `dotSize`, `statusBottom`, `batterySmallHeight`; new
  derived `reservedTop`, `reservedBottom`.
- Mockups: bar-active.png (backdrop over the whole screen).

## Cause

Not Hyprland's blur settings (blur on, xray off). Since #59 the dots and the bottom
bar reserve strips, and the overlay stopped at them (measured: y 38, h 599 of 675), so
nothing there was dimmed or blurred. `ExclusionMode.Ignore` should ignore reserved
space, but Quickshell 0.3.2 sends `set_exclusive_zone(0)` for it, not -1
(WAYLAND_DEBUG); an explicit `exclusiveZone: -1` is sent as 0 too.

## Approach

1. Theme / tokens.md: derived `reservedTop` = `marginTop` + `dotSize`,
   `reservedBottom` = `statusBottom` + `batterySmallHeight`; Bar.qml reserves with it.
2. Overlay, CardHost, Launcher, the lock preview: negative `margins` of those sizes
   (Hyprland honours them), so each is full screen and window coordinates are screen
   coordinates again (cards are placed by screen position).
3. Comments that relied on `ExclusionMode.Ignore` corrected.

## New dependencies

None.

## Edge cases to test

- Overlay, card, launcher, lock preview: each 0 / 675 (full screen).
- A card opens above its pill; the launcher at `launcherTop`.
- The dots stay sharp above the blur (Overlay layer).

## Open questions

None.
