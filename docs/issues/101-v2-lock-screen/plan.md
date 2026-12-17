# #101 — feat(lock): lock screen in v2 style

Issue: https://github.com/alexander-friberg/satsuma/issues/101
Branch: `feat/101-v2-lock-screen`

## Goal

The lock screen uses v2 parts and behaves exactly as before (Q1 → ok): clock 44 / 300
with the date under it, the password field as the v2 search field, `glassFill` behind
it.

## References

- Design doc sections: §1 principles, §1.2 coloring, §4.3 architecture rules, §6 Q6
  (clock sizes, factual note only)
- Mockup files: `docs/design/lock-screen.md`, `docs/design/v2/README.md` (Q4, §4 Clock,
  §6 Search field)
- Tokens used: `fontClockLarge` 44, `fontWeightLight`, `textPrimary`; `fontBody` 12,
  `fontWeight`, `textSecondary`; `clockBaselineBottom` / `dateBaselineBottom` (their
  difference, 24, is the date's baseline offset); `glassFill`; `launcherWidth`,
  `launcherPadding`; `lockClockY`, `lockGap`, `scrim` (kept). Removed: `fontClockLock`.
- Mockups to compare: none (no lock mockup). Compare against the active bar's clock and
  date and the launcher's field (v2/README.md §4, §6).

## Approach

1. `shell/components/LockContent.qml`: the clock as the active clock (`HH:mm`, 44 /
   light, `textPrimary`); a new date line under it (`ddd d MMM`, 12, `textSecondary`),
   placed by baseline like the active bar; the field at the launcher's width,
   `lockGap` below the date, with a `glassFill` pill of its shape behind it.
2. `shell/theme/Theme.qml`: remove `fontClockLock` (no users left).
3. `docs/design/lock-screen.md` layout table; `tokens.md` (`fontClockLock` removed,
   `fontClockLarge`, `fontWeightLight`, `lockGap`, `scrim` notes); design doc §6 Q6
   note.
4. Lint; visual check with `satsuma previewLock` (region capture only).

`LockScreen.qml` (PAM, session lock, preview) stays unchanged: behaviour is unchanged.

## New dependencies

None.

## Edge cases to test

- Wrong password, PAM error, too many tries: placeholder text (unchanged code path).
- Busy: the field takes no input while PAM checks (unchanged).
- No wallpaper: `scrim` base, Backdrop over it.
- Every monitor gets the same content (unchanged: one surface per screen).
- reducedMotion: nothing animates on the lock screen.

## Open questions

None. Q1 answered. Agent decisions are in the devlog.
