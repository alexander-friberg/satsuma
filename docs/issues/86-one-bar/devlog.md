# #86 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshots, inactive, mid-transition (~120 ms), active, power card by
key, closed again (not committed: Alex's terminal behind) vs bar-inactive.png and
bar-active.png.
Matches: both resting states look as before #86; mid-transition the clock, the
battery, the arc and the pills move together from the one bar; the power card opens
on the power pill; after closing the compact status is back.
`hyprctl layers`: inactive `satsuma-bar` on Top; active `satsuma-overlay` Top, bar
on Overlay above it, `satsuma-card` above the bar.
Not tested here: mouse clicks (no pointer tool in this session) and a second monitor
(only one connected). The click handlers are unchanged; the mask covers the whole
bar while active.

## 2026-12-17 — decisions

**What happened:** Planned and built in one pass.

**Why / decision (agent decisions, Alex to confirm):**
- Layering: the bar moves from Top to Overlay while the active state is up, so it
  sits above the dim and blur, and drops back to Top when closed, so fullscreen
  windows still cover it as before. Tested live that Quickshell moves the surface.
- The primary bar surface is screen-high minus the dots strip (transparent, input
  only where it acts), so the arc and the icons have room without resizing the
  surface during the transition.
- The charging bolt fades out in the active state, as before (the active row has no
  place for it).

**Follow-up:** #87 (minimal sizes, thinner lines) builds on this.
