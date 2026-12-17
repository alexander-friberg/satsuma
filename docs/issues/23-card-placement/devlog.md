# #23 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — switch over durMax; Alex confirms

**What happened:** Reviewer FAIL: switching played the Card exit (250) then enter
(250), 500 ms, over `durMax` 350 (§1.3, sequences too). Alex also confirmed all
pending agent decisions in chat ("I confirm all"): #21 arc offset / step / dimmed
settings slot / close only on launch, #22 off and muted glyphs, #23 outside click and
Esc close only the card, right-click again closes it.

**Why / decision:** Card gets `switching`: when the host switches straight to another
card, exit and enter both run at `durFast` (150 + 150 = 300 ms); a plain open or close
keeps `durNormal`. Agent decision: it keeps "exit, then enter" and the ceiling. The
Wi-Fi / Bluetooth cards show the `x` for now; their master switch comes with #26 / #27.

**Follow-up:** none

## 2026-12-17 — visual check

Compared: live screenshots (not committed; full screen) vs context-volume-card.png.
Opened through a temporary IPC hook (not committed) at the mockup's pill centre, since
moving Alex's pointer with ydotool didn't work (the pointer moved away; Alex was likely
using it).
Matches: Volume card above the quick-settings pill, outline + `surface`, title and `x`;
pressed ring around the volume icon in `outlineInBar`; a card opened at the right edge
(x 1840) is clamped to `marginX`; switching volume → another kind plays exit then
enter; closing the overlay removes the `satsuma-card` layer.
Differences: the card has no body yet (#25–#28), so it is shorter than the mockup;
the bottom edge and centring follow the rule. The real right-click path (pill position
via `mapToItem`) wasn't driven live, for the same reason.

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs). The card
surface takes input only over the card (mask), so the pills stay clickable to switch
cards and empty-space clicks reach the overlay, which closes the card first.

**Why / decision:** Agent decisions (confirmed by Alex, see above): outside click / Esc close only
the card (the overlay stays); right-click on the same icon again closes its card;
`pressedRing` / `pressedRingStroke` are new tokens for the values in
context-volume-card.md.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
