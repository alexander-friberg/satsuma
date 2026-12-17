# #26 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshots (not committed) vs cards.png (Brightness), opened through a
temporary IPC hook (not committed). The hook also switched night mode on for about a
second and back off (reversible; it's Alex's live setting, left off as found).
Matches: compact slider with `sun` and value, "Night mode" row with the compact switch
(OFF red, ON green), the warmth slider with `moon` and value appears while night mode
is on and collapses when it goes off; spacing `cardItemGap`.
Differences: the mockup's hint line under the warmth slider is not drawn (read as an
annotation). Not tested live: dragging the sliders (no pointer control; they call
the `Brightness` functions tested in #13).

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs). A Column
skips hidden children, so the warmth slider's gap would pop in; the gap is inside the
revealed box instead.

**Why / decision:** Agent decision, Alex to confirm: the hint line in the mockup is an
annotation, not part of the card.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
