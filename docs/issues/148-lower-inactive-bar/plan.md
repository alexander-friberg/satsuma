# #148 — fix(bar): lower the inactive bar so windows get taller

Issue: https://github.com/alexander-friberg/satsuma/issues/148
Branch: `fix/148-lower-inactive-bar`

## Goal

The inactive bar takes less height, so the active window is longer (Alex).

## References

- Design doc §3.2 window frame; #123 (compact status), #83 (negative margins)
- `docs/design/bar-inactive.md`
- Tokens changed: `reservedBottom` 64 → 48, `arcPeekHitHeight` 56 → 48
- Mockups to compare: none; Alex's request replaces the mockup's height

## Approach

1. `Theme.qml`: `reservedBottom` is its own value, no longer `statusBottom` +
   `statusHeight`, so the active pills keep their row. The peek's hit area gets the
   same height, so it doesn't cover the window.
2. Docs: tokens.md, bar-inactive.md, v2/README.md.

## New dependencies

None.

## Edge cases to test

- The chevron and the compact status fit between the window and the screen edge.
- The active pills, the arc and the dots don't move.

## Open questions

None.
