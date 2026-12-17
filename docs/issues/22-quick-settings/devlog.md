# #22 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshot of the pill (not committed; it's the pill only, kept as a
description for consistency) vs bar-active.png.
Matches: four icons in quarters, `outlineInBar` outline; volume shows `volume-x`
while the system sink is muted (`wpctl get-volume`: MUTED); Bluetooth, Wi-Fi, sun in
their on states.
Differences: none.

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (small issue; fewer review
runs). Clicks and scrolls weren't driven live: `ydotool` is installed and its
daemon runs, but a click a few px off the volume icon lands on Wi-Fi (66 px away) and
would cut Alex's connection, and this session with it; not worth the risk. They call the service functions tested in #12–#15.

**Why / decision:** Off / muted glyphs `bluetooth-off` and `volume-x` from Lucide
1.87.0 (agent decision, Alex to confirm). Right-click emits `openCard(kind)`; the
cards connect to it later.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
