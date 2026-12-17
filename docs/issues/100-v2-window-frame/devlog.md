# #100 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: a live `grim` capture (viewed, not committed: Alex's private window
content) vs bar-inactive.md's frame description. There is no v2 mockup of the window.
Matches: rounding is already small (Alex's #109 edit is live).
Differences: the border still shows the old config, because Hyprland hasn't reloaded
this branch. `hyprctl` can't reach the socket from the agent's shell (sandbox), and a
reload needs Alex's OK anyway (hyprland-lua skill §5). The captured window was alone on
its workspace, where Alex's own rule sets border 0, so a capture couldn't show the
hairline anyway. **Needs Alex** after merge: `hyprctl reload && hyprctl configerrors &&
hyprctl getoption general:border_size && hyprctl getoption general:col.active_border`
(expect 1 and `ffffff24`), and a look with two windows open.
Checked instead: dry run with stubbed `hl.*`. Border 1 and `rgba(ffffff24)` active and
inactive at scales 1, 1.25, 1.6, 2 and 3; rounding 10 / 8 / 6 / 5 / 3.

## 2026-12-17 — decisions

**What happened:** Q1 → ok (recorded on the issue): 1 px, white `.14`. #109 later set
rounding to 10, so "rounding 56 unchanged" now means "rounding unchanged at 10".

**Why / decision:** Agent decision, Alex to confirm: `border_size` is clamped to at
least 1, because `px(1)` rounds to 0 above scale 2 and the frame would disappear.
Hyprland takes the colour from the existing `glassBorderBar` token (no new token);
`outline` stays for the v1 parts that still use it.

**Follow-up:** none
