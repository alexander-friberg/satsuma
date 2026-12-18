# #148 — devlog

Newest entry first.

---

## 2026-12-18 — visual check

Compared: the bottom strip of the live shell (`grim -g`, scale 1.6) before and after. No
mockup: Alex's request replaces the mockup's height.
Matches: Hyprland reports 48 reserved at the bottom (was 64); the window frame ends about
26 physical px lower; the status row is between the frame and the edge; the arc and the
chevron are where they were, clear of the window.
Not checked: the peek's hover, the open active state (its positions don't use the changed
tokens), other scales, a second monitor.
Not committed: the captures (Alex's desktop).

## 2026-12-18 — 48, and the peek's hit area follows

**What happened:** Alex asked for "a bit lower", without a number.

**Why / decision:** 48 (agent decision, Alex to confirm): the chevron's top is 43 above
the edge, 47 with its hover lift. Going lower means moving the arc too. The hit area was
56 and would have taken clicks from the window when the window gap is small.

**Follow-up:** Alex's working copy has `gapsOut` 6 in `hypr/satsuma.lua`, uncommitted.
It isn't part of this change. If it stays, `Theme.gapsOut` and the docs need it too;
until then the status row and the dots sit about 3 px off centre.
