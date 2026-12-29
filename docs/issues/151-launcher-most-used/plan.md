# #151 — fix(launcher): list the most used apps first

Issue: https://github.com/alexander-friberg/satsuma/issues/151
Branch: `fix/151-launcher-most-used`

## Goal

With an empty search, the launcher lists the apps Alex uses most instead of the first
six by name.

## References

- Design doc §3.5, §4.3; #17 (`Apps`), #31 and #99 (launcher)
- `docs/design/context-launcher.md`
- Tokens used: none new
- Mockups to compare: `docs/design/v2/context-launcher.png` (layout unchanged)

## Approach

1. `services/Apps.qml`: count each launch by desktop entry id in
   `~/.local/state/satsuma/launches.json` (`FileView`). Without that file, start from
   Noctalia's `usage_counts.json`. `withUses()` gives the apps with their counts;
   `search()` breaks ties by count, then by name.
2. `modules/Launcher.qml`: take that list on opening, so rows don't reorder while the
   card closes.
3. Docs: design doc §3.5, context-launcher.md.

## New dependencies

None.

## Edge cases to test

- No counts at all, a malformed file, counts kept across a restart
- Many launches in a row
- An app Noctalia lists under two paths

## Open questions

None.
