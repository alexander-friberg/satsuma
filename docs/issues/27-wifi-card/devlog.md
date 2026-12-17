# #27 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — Alex confirms

**What happened:** Alex confirmed every agent decision of this issue in chat ("I confirm
all"), after the merge, and asked for an issue for password entry: #70 (needs-alex,
Q1/Q2 on the field's look and the wrong-password case).

**Why / decision:** The decisions below stand as made.

**Follow-up:** #70

## 2026-12-17 — visual check

Compared: live screenshots (not committed: they show neighbours' network names) vs
cards.png (Wi-Fi), opened through a temporary IPC hook (not committed).
Matches: master switch (ON, green) in the title row instead of the `x`; the connected
network first and selected with "connected"; strength glyphs; locks on secured
networks that aren't saved; row spacing as in the mockup.
Differences: Alex's area shows 9 networks, so the first version grew past the mockup's
size; the list now stops at `cardRowsVisible` 6 and scrolls.
Not tested live: radio off (switching Wi-Fi off would cut this session), connecting,
scrolling (no pointer control).

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs). The
strength → glyph mapping moved from CompactStatus into `Wifi.strengthGlyph` so the
card shares it. A clipped Flickable would cut the rows' outlines (they draw past the
body to `rowCardInset`), so it is widened by the bleed.

**Why / decision:** Agent decisions, Alex to confirm: `cardRowsVisible` 6; radio off
shows an empty state ("Wi-Fi is off") rather than hiding the list; the lock is shown
only on secured networks that aren't saved (as in the mockup); a network that needs a
password can't be joined from the card yet.

**Follow-up:** password entry for new secured networks: #70.

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
