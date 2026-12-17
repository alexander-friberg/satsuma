# #31 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshot (not committed) vs context-launcher.png, opened with
`qs -p shell/ ipc call satsuma toggleLauncher`.
Matches: 640-wide card centred near 24% height; the search field as a full pill in the
title slot with the caret (focused); divider; result rows with glyph, name and
category in `textMuted`, the first selected; key hints right-aligned at the bottom.
Differences: the empty query lists six apps by name (the mockup shows a typed "te").
Not tested live: typing, ↑/↓, Enter (no safe keyboard input: `ydotool type` would go
to Alex's focused window if the launcher didn't hold the keyboard); filtering is
`Apps.search` from #17. IPC open / close: the `satsuma-launcher` layer maps and
unmaps.

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs). qmllint
flagged `Workspaces.focusedName` read from ShellState (same folder: not resolved as a
singleton, #20), so the IPC handler in shell.qml passes the name in.
`hypr/satsuma.lua`: `luac -p` OK; a dry run with a stubbed `hl` makes no bind calls
with `shellBinds = false` (config 1, curves 2, animations 10, layer rules 2).

**Why / decision:** Alex decided the key on #31 (SUPER + Space). Agent decisions,
Alex to confirm: the bind stays off until #32 because Noctalia's launcher owns SUPER +
Space today (`binds/noctalia.lua`); `launcherHintGap` 32; empty query lists apps by
name, no match shows no rows.

**Follow-up:** #32 turns `shellBinds` on.

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
