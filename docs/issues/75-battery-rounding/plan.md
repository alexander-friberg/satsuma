# #75 — fix(components): battery segment rounding

Issue: https://github.com/alexander-friberg/satsuma/issues/75
Branch: `fix/75-battery-rounding`

## Goal

Battery segments fill as the mockups show: rounded to the nearest segment, at least
one while there is any charge (Alex on #75, recorded on the issue).

## References

- cards.md → Battery card; tokens.md `batterySegments`; #18 (BatteryGlyph), #30
- Tokens used: none new.
- Mockups to compare: cards.png (78% → 3 of 4), bar-inactive.png

## Approach

1. `BatteryGlyph.qml`: pure `filledOf(level, segments)`: 0 at 0%, else
   `max(1, min(segments, round(level × segments)))`. Applies to all three batteries.
2. cards.md and tokens.md describe the rule.

## New dependencies

None.

## Edge cases to test

- 0% → 0; 1% → 1; 78% of 4 → 3; 100% → all; 35% of 6 → 2.

## Open questions

None.
