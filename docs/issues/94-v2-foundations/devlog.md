# #94 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshots of the inactive bar and the power card over the active
bar, after the Hyprland reload (not committed: Alex's terminal).
Matches: unchanged from before #94, as intended.

## 2026-12-17 — decisions

**What happened:** Alex answered the v2 questions (spec Q1–Q4): Q1 (#96) keep the
close `x`, drop the window controls and the hamburger; Q2 (#96), Q3 (#100) and Q4
(#101) ok. He confirmed
every agent decision in the spec (§10). Recorded in the spec here.

**Why / decision (agent decisions):**
- Hyprland's blur strength is not changed: it is set in Alex's own config
  (`looknfeel`, size 6, passes 3; touching it is his live config, autopilot S5),
  and the live backdrop already reads as strongly blurred as the mockup.
- `ignore_alpha` 0.42 on the glass layers: blur behind glass (.45 / .72) and solid
  text, not behind shadows (≤ .40) or transparent areas.
- Type tokens get generic names (`fontCaption` 11 … `fontInput` 18), so they don't
  collide with the v1 tokens still in use; the clock sizes change in #97 / #98.

**Follow-up:** none
