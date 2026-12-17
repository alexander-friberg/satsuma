# #84 — fix(bar): active-state battery matches the inactive one

Issue: https://github.com/alexander-friberg/satsuma/issues/84
Branch: `fix/84-active-battery`

## Goal

The battery always looks like the inactive state's (Alex, #84): the active bar uses
the small battery too, replacing bar-active.png's large four-segment one.

## References

- bar-active.md → Layout (Battery row); bar-inactive.md; tokens.md battery rows; #18,
  #20, #30
- Tokens used: `batterySmallWidth/Height`, `batterySegments` (BatteryGlyph's
  default); removed `batteryLargeWidth/Height`. `batteryLargeSegments` stays for the
  battery card.
- Mockups: bar-inactive.png (the battery to match).

## Approach

1. ActiveBar: the battery item and glyph use the small size and the default segments.
2. Theme / tokens.md: drop `batteryLarge`; `batterySmall` and `batteryLargeSegments`
   descriptions updated. bar-active.md's Battery row describes the change.
3. From the #83 review: the dots surface reserves `reservedTop`.

## New dependencies

None.

## Edge cases to test

- Both states show the same glyph and segment count; the click still opens the
  battery card; no battery → hidden, the mail pill stays in place.

## Open questions

None.
