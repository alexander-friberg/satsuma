# #101 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: `satsuma previewLock`, captured as a centre region only (`grim -g`, logical
coordinates; monitor 1920×1080 at scale 1.67). Not committed: it shows Alex's
wallpaper, and no earlier issue committed one. Compared against v2/README.md §4 (active
clock and date) and §6 (search field), because the lock screen has no mockup.
Matches: the clock is light, thin digits at 44 in `textPrimary`; the date
`Thu 17 Dec` is centred under it in `textSecondary`; the password field is a full
pill about 616 px wide (the launcher's) with the `lock` glyph and "Password" in
`textTertiary`, its glass backing reading like the launcher's field on its card. No
outline colour; nothing clipped.
Differences: none. The preview was closed again straight after the capture.
Not captured: the wrong-password states, because the preview checks no password. That
code path is unchanged (`fail()` sets the placeholder).

## 2026-12-17 — decisions

**What happened:** Q1 → ok (recorded on the issue).

**Why / decision:** Agent decisions, Alex to confirm:
- "`glassFill` behind it" is read as a `glassFill` pill directly behind the password
  field: the launcher's field is `fillHover` on a `glassFill` card, so over the
  wallpaper the lock field looks the same. Not a panel behind the whole content.
- The date sits as in the active bar: baseline `clockBaselineBottom` −
  `dateBaselineBottom` (24) below the clock's. No new token.
- `lockGap` 48 is measured from the date now (it was from the clock); `lockClockY`
  is unchanged.
- The field takes the launcher's width (`launcherWidth` − 2 × `launcherPadding`, 616)
  instead of the default (− 2 × `cardPadding`).
- `fontClockLock` 64 is removed, since it has no users left. `scrim` stays the opaque
  base, because a lock surface needs an opaque colour and v2 has none.
- Clock format `hh:mm` → `HH:mm` to match the bar (both are 24-hour in Qt without AP).

**Follow-up:** none
