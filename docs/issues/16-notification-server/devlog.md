# #16 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — implementation and tests

**What happened:** Built `services/Notifications.qml` and `Config.notificationLimit`.
The notification bus on this machine is owned by noctalia (Alex's current shell),
not Mako, so the tests ran on a private D-Bus session (`dbus-run-session`) and
nothing of Alex's was stopped (owner afterwards: still noctalia).
- `notify-send` (Spotify, kitty) → two rows, newest first, glyphs music / terminal.
- `notify-send -r <id>` → the first run showed the row didn't change: Quickshell
  updates the existing Notification instead of emitting a new one. Fixed by
  following `summaryChanged` / `bodyChanged`; re-run: row updated in place, no duplicate.
- Dismiss one → row and server entry gone. Clear all → 0 rows, 0 tracked.
- Flood of 25 parallel `notify-send` with limit 10 → 10 rows, 10 tracked, oldest
  dismissed; with no limit hit (first run) all 26 rows arrived. No errors.
- `ageOf`: now, now, 1m, 5m, 1h, 3h, 2d; a future time → now. `glyphOf`: Spotify →
  music, firefox → globe, kitty → terminal, unknown → mail, Discord → smartphone,
  blueman → bluetooth.
qmllint: only the singleton exception.
UI stalls under a flood can only be judged with the card (#24); the service inserts
rows one by one into a ListModel.

**Why / decision:** Agent decisions in plan.md "Open questions".

**Follow-up:** #24 (notification card), #18/#22 (mail pill badge)

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
