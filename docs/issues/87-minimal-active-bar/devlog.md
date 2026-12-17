# #87 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — review findings

**What happened:** The first review found stale docs (badge values, glyph stroke,
row border, §6.6) and a side effect: the switch discs grew with `stroke` 3, because
disc = size − 2 × (stroke + gap).

**Why / decision:** Agent decision: the discs keep their mockup size (50 / 24),
and the gaps widen (`switchGap` 8 → 10, `switchCompactGap` 5 → 7), so only the line
gets thinner. Docs fixed. The clock's grow animation now scales 36 → 48 instead of
36 → 64, so it is gentler.

**Follow-up:** none

## 2026-12-17 — visual check

Compared: live screenshots before / after of the active bar, the Wi-Fi card opened
by key, and the inactive bar (not committed: Alex's terminal behind) vs
bar-active.png, cards.png, bar-inactive.png.
Matches: layout and order as in bar-active.png; the pressed ring sits inside the
56 pill; card outlines are lighter; the inactive bar is unchanged apart from the
thinner arc peek.
Intentional differences: everything in the active bar is smaller than the mockup
(Alex, #87), and every outline is 3 instead of 5.

## 2026-12-17 — decisions

**What happened:** Q1 → ok, Q2 → no screenshot round: the agent picks the sizes
(recorded on #87 before this run).

**Why / decision (agent decisions, Alex to confirm):** the sizes in plan.md. Pills
56 high (the bar battery's scale), icons 28 in pills, 40 on the arc, clock 48, a
bit more space between the right pills. The launcher search field and the lock
clock keep their size through new tokens, since #87 is about the active bar. The
Hyprland border (`strokeFrame` 6) is not changed: Q1 named the shell's outlines.

**Follow-up:** none
