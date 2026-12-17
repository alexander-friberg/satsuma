# #32 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — questions, reading the live config

**What happened:** The issue assumed Waybar, Mako and Wofi; Alex's live config (read
only) starts **Noctalia**, whose binds also own SUPER+Space, the control-center keys
and the media keys, and which draws the wallpaper (hyprpaper isn't running). Asked
Q1–Q5 on the issue (stop point S5); Alex: "ok to all".

**Why / decision:** As answered. Agent decisions, Alex to confirm: the switch-on test
`package.loaded["binds.noctalia"] == nil` (Alex's hyprland.lua loads satsuma.lua live,
so a plain `true` would have taken Noctalia's keys at the next reload on this branch);
the browser id is `zen` (the .desktop file; `zen-beta` in vars.lua is a command name);
volume steps of 5 % capped at 100 % (`-l 1`).

**Follow-up:** none

## 2026-12-17 — review: hyprpaper isn't installed

**What happened:** Reviewer FAIL: hyprpaper isn't installed (`pacman -Q hyprpaper`
finds nothing), so the plan and dependencies.md were wrong, and the steps would start
a missing program.

**Why / decision:** New package, needed because Noctalia drew the wallpaper and §3.7
keeps hyprpaper for that (Alex, Q3). Added step 0 for Alex to install it (stop point
S4: needs sudo). Also from the review: step 4 says to log out if the reload keeps the
old Lua state, and `toggleCard` clears `requestedCard` before setting it, so a request
that was never placed can be repeated.

**Follow-up:** none

## 2026-12-17 — visual check: keys and font pass

Compared: live screenshots (not committed: network and device names) vs bar-active.png
and cards.png.
Keys (through the IPC, not real key presses): `toggleCard power / wifi / bluetooth`
open each card on its pill from a closed and from an open overlay; the same call
closes it. First try failed from a closed overlay: the scene had no size yet, so the
card went off-screen (x −129). Fixed by placing it after the first layout.
Fonts (§6 Q6): card titles 32 match cards.png (mono already); the clock 64 has the
mockup's digit height (≈ 44 vs 42 px) and is ≈ 15 % wider (bar-active.png uses a
proportional face). Proposal: keep every size. Alex to confirm.
Not tested: real key presses (`shellBinds` stays off while Noctalia's binds load) and
the switch itself; these are Alex's steps in switch-over.md.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
