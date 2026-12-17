# #85 — feat(hypr): boxier window corners

Issue: https://github.com/alexander-friberg/satsuma/issues/85
Branch: `feat/85-boxy-corners`

## Goal

Window corners look boxier (Alex, #85): the curve starts later along each edge.
`radiusFrame` stays 56; the corner shape becomes a squircle through Hyprland's
`decoration.rounding_power`.

## References

- Issue #85, Q1 → ok (squircle via `rounding_power`, about 4, final value by eye).
- satsuma-design.md §4.5 (Hyprland mapping); bar-inactive.md (the window frame);
  tokens.md Radius table; #9, #62 (frame values in logical px).
- Tokens used: `radiusFrame` 56, new `radiusFramePower` 4.
- Mockups: bar-inactive.png (the frame; the mockup's corner is circular, the change
  is Alex's).

## Approach

1. tokens.md: new `radiusFramePower` 4 in the Radius table.
2. Theme.qml mirrors it; hypr/satsuma.lua: `T.radiusFramePower`, applied as `decoration.rounding_power`
   (a plain number, not px-scaled).
3. satsuma-design.md §4.5 mapping row; bar-inactive.md frame description.
4. Reload, check `hyprctl getoption decoration:rounding_power` and `configerrors`,
   look at a window corner.

## New dependencies

None.

## Edge cases to test

- Config reloads with no errors; floating windows and dialogs get the same corner
  (rounding_power is global); the shell's own surfaces are unaffected (QML radii).

## Open questions

None (Q1 answered). Final value by eye: Alex to confirm 4 on his screen.
