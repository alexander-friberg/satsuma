# #25 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---


## 2026-12-17 — Alex confirms

**What happened:** Alex confirmed every agent decision of this issue in chat ("I confirm
all"), after the merge; also recorded as a comment on the issue.

**Why / decision:** The decisions below stand as made.

**Follow-up:** none

## 2026-12-17 — visual check

Compared: live screenshot (not committed) vs cards.png (Volume) and
context-volume-card.png, opened through a temporary IPC hook (not committed).
Matches: compact slider with icon and value, "Mute" row with the compact switch on
the right, "Output" label, the output as a selected list row with "active"; spacing
as measured. Live state: Alex's sink is muted at 100%, so the switch is ON (green)
and the slider shows `volume-x`; only one output ("Built-in Audio Analog Stereo",
elided in the row).
Differences: none beyond the sample data (one output, muted).
Not tested live: dragging, switching and selecting (no pointer control; they call
the `Audio` functions tested in #12).

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs).

**Why / decision:** Agent decisions, Alex to confirm: card spacing tokens
`cardItemGap` 20, `cardSectionGap` 24, `cardLabelGap` 12 (measured; meant for every
card body); the Mute switch is checked when muted, so "OFF = red" means sound on, as
the mockup shows red at 62%; output glyph `headphones` when the name mentions
head(phone|set) / buds, else `speaker`.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
