# #76 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check (preview only)

Compared: live screenshot of `previewLock` (not committed) vs overview.png /
bar-active.png (large clock, backdrop) and context-launcher.png (field).
Matches: clock `HH:mm` at 64 centred at 0.35 of the height; the field `lockGap` below
it with the `lock` glyph and "Password"; the dimmed `scrim` background (no wallpaper
set).
Differs: the preview is an ordinary overlay window, so Noctalia's bar and the dev
shell's bars still drew over its top and bottom. The real lock is a session lock and
covers everything, so this only affects the preview.
Not tested live: **the real lock was never triggered.** It would lock Alex's running
session, and only Alex's password unlocks it. So PAM, the wrong-password path,
several monitors and the restore after a crash are untested. Alex should try `satsuma
lock` once, with a TTY to fall back on (recovery steps in lock-screen.md: restart the
shell from the TTY and call `satsuma lock` again; Hyprland has no force-unlock).

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs). Found
while testing: SearchField takes Esc as `cancelled` (it doesn't bubble), so the preview
listens to that. The success path resets the field, because the lock surfaces can
outlive one lock and the field would otherwise stay disabled. Hyprland reloaded with
the branch's satsuma.lua: no config errors, `misc:allow_session_lock_restore` true.

**Why / decision:** Alex approved a Satsuma lock screen designed from the tokens (Q1).
Agent decisions, Alex to confirm:
- Layout: clock centre at `lockClockY` 0.35, field `lockGap` 48 below; the field is
  the full pill (not in a card).
- Lock goes through the `satsuma lock` IPC instead of `loginctl lock-session`:
  Quickshell has no logind listener, and no idle daemon runs. Until #32 starts the
  shell for real, Lock only works when the dev shell runs.
- PAM service `login`; failure texts "Wrong password", "Too many tries", "Couldn't
  check the password".
- No open or close animation.
- `Config.wallpaper` stays "" (plain `scrim` behind the backdrop) until a wallpaper is
  set up (#32).

**Follow-up:** none

## 2026-12-17 — review notes, Alex confirmed

**What happened:** Reviewer PASS, with a robustness note: `pam.start()` failing without
`error` would leave the field disabled. Now it fails the attempt ("Couldn't check the
password"). Corrected the restore wording: a restarted shell starts unlocked and takes
the lock over only when `satsuma lock` is called again; the earlier recovery command
(`hyprctl keyword`) was wrong for Lua mode and is replaced by the steps in
lock-screen.md.

**Why / decision:** Alex confirmed all the agent decisions above ("I confirm all"),
recorded on #76.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
