# #30 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshot (not committed) vs cards.png (Battery), opened through a
temporary IPC hook (not committed), with Alex's real battery: 35%, "2 h 18 min left",
health 76%, capacity 38.9 / 51.0 Wh, 629 cycles, profile Balanced.
Matches: glyph in the bar style with the percentage and time beside it; "Health" and
its percentage over the read-only meter; capacity and cycles lines in `textMuted`;
"Power profile" and three tiles, the active one outlined; spacing as measured.
Differences: the glyph fills by `ceil` (BatteryGlyph, #18), so 35% shows 2 of 4
segments; the mockup shows 3 of 4 at 78% (rounding down). Left as is: changing it
would change the bar's batteries too. Raise with Alex.
Not tested live: charging and full states, switching profile (no pointer control;
`setProfile` is from #11).

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs). The
battery's MouseArea also fixes the #20 note: a click on the large battery used to
reach the overlay's empty-space handler and close it.

**Why / decision:** Agent decisions, Alex to confirm: `batteryCard` 112 × 52,
`batteryCardGap` 24, `cardLineGap` 8 (measured); the bolt (`zap`, as in the compact
status) marks charging; the time line reads "3 h 40 min left" / "… to full" /
"Fully charged" and hides when unknown; the Health section hides when the hardware
reports no health.

**Follow-up:** segment rounding (ceil vs the mockup): ask Alex.

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
