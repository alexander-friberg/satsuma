# #18 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — implementation

**What happened:** Built BatteryGlyph, Arc, CompactStatus, ArcPeek, Bar; tokens
measured from bar-inactive.png (battery body 58 × 28, stroke ≈ 3, six segments of
≈ 4.5 with gaps ≈ 3.5, nub ≈ 3 × 7 six px from the body; items 24 apart; battery
bottom 34 above the edge; chevron bottom 10 above the arc's outer edge; arc ≈ 422
wide at the bottom edge, apex ≈ 39 up; segments `#d9d9d9`, outline white, arc
`#8a8b8e` = `outlineInBar` over the dark bar).
qmllint: the new `modules/` directory needed a fresh Quickshell run before imports
resolved (stale `.qmlls.ini` build dir). Then one false positive: `PanelWindow`
is `isCreatable: false` in Quickshell's qmltypes (`PanelWindowInterface`); it is
created through a proxy and works. Silenced inline (`// qmllint disable
uncreatable-type`) on that line; everything else clean (singleton exception on Theme).
The visual-check skill's `hyprctl dispatch workspace 9` fails with the Lua config;
the working form is `hyprctl dispatch 'hl.dsp.focus({ workspace = 9 })'`.

**Why / decision:** Agent decisions in plan.md "Open questions".

**Follow-up:** visual-check skill dispatch syntax (chore); #19 dots, #20 opening

## 2026-12-16 — visual check
Compared: live bar on eDP-1 (scale 1.6, empty workspace 9, region capture of the
bottom strip; not committed: Alex's noctalia media widget overlaps the bottom
center) and `screenshots/bar-inactive-states.png` (the same components on an opaque
`scrim` preview layer, plus battery 100 / 50 / 17 / 10 low / 0 % and every Wi-Fi
glyph) vs bar-inactive.png.
Matches (logical px): layer `satsuma-bar` 1200 × 72 at the bottom, layer Top;
clock left edge 57.5 (marginX 56 + glyph bearing); battery 68 × 28 with its bottom
34.4 above the edge; items 24 apart; arc peek ≈ 416 wide at the edge, apex outer
edge 37 + 2.5 up; chevron 34 × 16, 10 above the apex; live state: 35% → two of
six segments, Wi-Fi full signal.
Differences:
- Relative size: everything is 1.6× larger relative to the screen than in the
  mockup (logical px at scale 1.6). **Needs Alex** (plan, open question 1).
- Chevron: `outlineInBar` here, white in the mockup: intentional (tokens: chevrons
  are outline-colored).
- Wi-Fi glyph: 40 × 31 at `iconBar` 44 vs ≈ 35 × 26 in the mockup: intentional
  (token says `iconBar`; same family of difference as the #27 lock icon note).
- Clock: JetBrains Mono (token) vs a proportional font in the mockup (design doc §6
  Q6).
- Battery segments: slightly wider, fewer-looking than the mockup's thin bars
  (±1 px each): fine.

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
