# #146 — fix(bar): centre the workspace dots between the screen edge and the window

Issue: https://github.com/alexander-friberg/satsuma/issues/146
Branch: `fix/146-centre-workspace-dots`

## Goal

The workspace dots sit vertically in the middle of the space between the top screen edge
and the window frame (Alex).

## References

- Design doc §3.2 window frame, §3.3 bar modules; #123 did the same at the bottom
- `docs/design/bar-inactive.md` → Workspace dots
- Tokens used: `reservedTop`, `gapsOut`, `dotSize` (none new)
- Mockups to compare: none; Alex's request replaces the mockup's height

## Approach

1. `Bar.qml`: the dots' `y` = (`reservedTop` + `frameGap` - `dotSize`) / 2. `frameGap`
   moves up to the monitor's scope, so both surfaces use the same one.
2. Docs: bar-inactive.md, tokens.md, v2/README.md.

## New dependencies

None.

## Edge cases to test

- The windows, the reserved strip and the compact status don't move.
- The dots stay inside their surface (28 high).

## Open questions

None.
