# #113 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: region captures (`grim -g`, logical coordinates) of the inactive bar strip,
the active state's bottom, the launcher and the Wi-Fi card, against the previous size
(earlier captures in this session). Not committed: the active state and launcher show
Alex's windows blurred or dimmed behind them.
Matches: everything is 1.6× its old size. The status clock is about 20 physical px
tall (was about 11). Battery and mail pills sit at the left margin; quick settings
and power at the right margin, fully on screen. The arc, the clock and the date are
centred. The launcher (640 wide) fits with room on both sides. The Wi-Fi card with 8
networks keeps a wide gap to the top edge.
Differences: none needing a fix.

## 2026-12-17 — restart and the real scale

**What happened:** Alex OK'd restarting the shell. The agent's restart ran inside its
sandbox, which can't reach the Hyprland socket, so the shell came up without
workspaces. A second attempt outside the sandbox was blocked by auto mode. Alex's `!`
restart ran sandboxed too. Logging out and back in fixed it: autostart runs
`run-shell.sh` from the checkout, then on this branch. Note for next time: restart
the shell from a real terminal or by re-login, never from the agent's shell.
The monitor is configured at 1.67, but Hyprland runs it at **1.6** (the old
`QT_SCALE_FACTOR` was 0.6250 = 1/1.6, and captures map 1200 × 675 logical to
1920 × 1080).

**Why / decision:** Alex: "follow Hyprland". Agent decision, Alex to confirm: the
Hyprland window frame keeps dividing by the scale (`px()`, #62), because Alex tuned
rounding 10 and the hairline on it (#109, #100). Following the scale there too would
change them to 16 rounding and a 2 px border.

**Follow-up:** none
