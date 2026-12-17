# #98 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — reviewer round 1

**What happened:** FAIL: (1) `scaleHoverGlyph` was dropped from tokens.md but IconButton
still uses it; (2) ArcLauncher and QuickSettings drew fills themselves (hover circle,
name-tag chip, lit segment), which only base components may (design doc §4.3).
**Decision:** The tokens.md row is back. New `HighlightPlate.qml` (the `fillPressed`
plate) and `NameTag.qml`, documented in components.md; the modules compose them.
Also fixed components.md → Backdrop (`scrimBar`).

## 2026-12-17 — visual check

Compared: live screenshots of the active state (opened by IPC) and of the sound card
open over it (not committed) vs v2/bar-active.png and v2/context-volume-card.png.
Matches: the arc 560 / 70 at y 1000 with the five icons 38 above it, the light clock
with "Thu 17 Dec" under it, the four glass pills (94% battery, mail "6", four
segments, power), the sound card clamped flush with the power pill and its segment
lit. Closing returns to the inactive bar.
Not checked live: icon hover (circle + name tag) and segment hover (needs the
pointer on Alex's session); the blur strength (Hyprland's global blur in Alex's own
config, spec "blur 24"; S5, not changed).

## 2026-12-17 — decisions

**What happened:** v2 active bar on the #86 one-bar scene.

**Why / decision (agent decisions):**
- Clock and date are placed by their baselines, measured on the mockup (y 992.5,
  1016); the spec's "top at y 950" is the text box, which depends on the font's
  line height.
- Pill icon → text gap 6 (measured 6–8 between the glyph and the text's ink).
- Cards from quick settings centre on their segment (spec §7 "centred on its
  opener"; v1 centred on the pill). Keyboard-opened cards (#32) do the same.
- The pill keeps v1's press shrink (`scalePress`); v1's hover grow is dropped (the
  spec gives pills no hover; quick-settings segments light up instead).
- Name tags use the desktop entry's name (`Apps.nameOf`); an app that isn't
  installed shows no tag (and stays dimmed, as before).
- Lit segment and hover circle fade with `durFast` / `easeExit` both ways (fades).
- Blur 24 is not set: the blur strength lives in Alex's Hyprland config (S5), as in
  #94.

**Follow-up:** —
