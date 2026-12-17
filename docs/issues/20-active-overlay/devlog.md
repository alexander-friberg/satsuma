# #20 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — review fix: Backdrop component

**What happened:** Reviewer FAIL: the dim and the scrim were `Rectangle` fills in
`Overlay.qml`, but only base components draw fills (§4.3.2, components.md).

**Why / decision:** New base component `Backdrop.qml` (dim + scrim, fills only),
listed in components.md; the overlay keeps the fade. §1.5 now says mixed-scale
monitors aren't handled yet (#32). Behaviour unchanged.

**Follow-up:** none

## 2026-12-17 — visual check

Compared: live screenshots (run with `scripts/run-shell.sh`, scale 1.6 → factor
0.625; not committed, they show Alex's terminal) vs bar-active.png and
bar-inactive.png.
Matches: open state: blur + dim, scrim, large battery, mail, arc, large clock under
it, quick-settings and power pills where bar-active.png has them; dots on top.
Closed state: compact status, arc peek and chevron back; overlay unmapped.
Differences:
- The overlay starts below Noctalia's top bar (34 px): Noctalia's exclusive zone;
  goes away with #32. Not a Satsuma issue.
- Inactive bar overlaps windows: no exclusive zone yet, #59.
- Edge cases (checked with `hyprctl layers` after IPC calls): open → close → open in
  a row ends open; after a close the overlay is still mapped at 0.1 s (animation) and
  gone at 0.5 s; with `reducedMotion` it opens and is gone 0.1 s after closing.
  `revealOnEdgeHover` not tried (default off).
- Hyprland values from #9 (rounding 56, border 6, gaps 16) are logical px, so on
  this screen they are 1.6× the mockup while the shell is now 1:1. Needs Alex
  (PR "Needs your attention").

## 2026-12-17 — blur, dots, launch script

**What happened:** No blur while the overlay matched two layer rules (`^satsuma-`
no-anim and the overlay's blur). Split into one rule per layer
(`^satsuma-(bar|dots|card|launcher)$` no-anim; the overlay rule has no-anim + blur +
`ignore_alpha`); after `hyprctl reload` (Alex approved) the blur shows. Tried logging
from the module with `print` first: it doesn't reach hyprland.log, markers removed.
The overlay covered the dots (both on Top); dots now on Overlay, overlay on Top.

**Why / decision:** `scripts/run-shell.sh` is the one way to start the shell at 1:1
(reads the focused monitor's scale with `hyprctl monitors -j`). Mixed-scale monitors
aren't handled yet: noted for #32.

**Follow-up:** none

## 2026-12-17 — first run; shell size → match the mockups

**What happened:** Overlay, ActiveBar, ShellState (moved to `services/`: a
same-folder singleton isn't resolved as one by qmllint), IPC and the inactive-bar
hand-off are written; `scripts/lint.sh` clean (35 files). `qs ipc call satsuma
toggleOverlay` opens and closes it; the layer unmaps after the close animation.
At scale 1.6 (logical 1200 × 675) the 1920-wide layout overflowed: the arc took half
the screen and the clock overlapped the quick-settings pill.

**Why / decision:** Alex chose "match the mockups" (chat, reverses the 2026-12-16
"keep 1.6×"): one design px = one physical px. Tested with `QT_SCALE_FACTOR=0.625`
(= 1 / 1.6): the active bar then matches bar-active.png. Still to do: make that the
documented launch (design doc §1.5, quickshell-qml skill, setup), decide whether the
Hyprland values (rounding, border, gaps) follow (#9 set them in logical px), and per-
monitor scales.

Open: no visible blur behind the overlay although the `satsuma-overlay` layer rule is
loaded (dim shows, text behind stays sharp). The overlay also sits below Noctalia's
bar (layer at y = 34) despite `ExclusionMode.Ignore`.

**Follow-up:** none yet

## 2026-12-16 — answers, size decision, new tokens

**What happened:** Alex's answers on this issue ("Ok to both"): no built-in keybind,
IPC `toggleOverlay` only (§6 Q1); `wallpaperDim` starts at 40% (§6 Q5). In chat Alex
chose to keep tokens in logical px, so at scale 1.6 the shell is 1.6× the mockup.

**Why / decision:** Six layout values the mockup shows weren't tokens; added from the
mockup / bar-active.md as agent decisions (plan → New tokens), Alex to confirm.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
