# #97 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshots of the inactive bar (status row, peek and chevron,
dots; not committed) vs v2/bar-inactive.png, and the active state opened and
closed by IPC.
Matches: status row at x 32 on the pills' line, clock 15 / 500, the 22 × 11 glyph
with one fill bar, bolt and Wi-Fi 15, 14 apart, with the text shadow; the floating
peek with the chevron 8 above it; 8 px dots with the 24 px capsule, top at 20.
Active state: the arc grows from the peek into place (now at `arcStroke` 2), the
battery scales up into the v1 battery place, the clock grows; closing reverses.
Not checked live: the peek's hover growth and chevron lift (needs the pointer on
Alex's session; the states and transitions are in BarScene / ArcPeek).

## 2026-12-17 — decisions

**What happened:** The v2 inactive bar on top of the #86 one-bar scene.

**Why / decision (agent decisions):**
- The arc keeps being one item (#86): it rests as the v2 peek and grows into the
  v1 active arc, so #98 only changes the active values and the sequence. Its
  stroke is `arcStroke` 2 in both states (v2's value; the v1 active arc was 3).
- The battery keeps travelling into the v1 active bar and scales up to
  `batterySmall` there; v2 fades it out instead (#98).
- The clock's weight can't animate: medium while inactive, regular while active,
  switching when the state changes.
- `shadowText` is a MultiEffect layer (`TextShadow.qml`), only while inactive.
- Dot: the capsule's states sit on an inner face, because WorkspaceDots gives each
  dot its own appear / leave states, which replaced Dot's on the first try.
- Battery glyph geometry for the bar (inset 1.5, radius 3) isn't in the spec:
  scaled from the card glyph measured in #96.

**Follow-up:** #98 (active arc values and the open sequence; battery pill)
