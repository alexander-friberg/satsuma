# #29 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check and command check

Compared: live screenshot (not committed) vs cards.png (Power), opened through a
temporary IPC hook (not committed). Matches: five rows with `lock`, `log-out`,
`moon`, `rotate-cw`, `power`; Lock selected (outline) on open; title and `x`.
Commands: a second temporary hook returned `Power.commandOf(action)` for every
action, without running anything: lock → `loginctl lock-session`, logout → `hyprctl
eval hl.dispatch(hl.dsp.exit())`, suspend / reboot / shutdown → `systemctl suspend |
reboot | poweroff`, unknown → nothing. A first attempt that called `Power.run` with
the dry-run variable set was blocked by the session's safety check (one mistake in
the dry-run path would log Alex out); the pure check covers the mapping, and `run`
only adds the log line and `execDetached`.
`hl.dsp.exit` and `hl.dispatch` exist (checked with `hyprctl repl 'return
type(hl.dsp.exit)'`, which doesn't call it); `hyprctl dispatch exit` is the old
hyprlang form.
Not tested live: clicking or pressing Enter on a row (it would act), the keyboard
moving the selection.

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs). The
card host's content became a FocusScope with a focused Loader, so the power list can
take the keyboard and Esc still reaches the host.

**Why / decision:** Agent decisions, Alex to confirm: the commands live in Config
(user settings, design doc §4.3.4); lock goes through logind so any locker works; the
card closes before the action runs; dry-run variable for testing.

**Follow-up:** lock screen after #32: no locker is installed besides Noctalia's.
Raise with Alex.

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
