# #24 — devlog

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

## 2026-12-17 — visual check and flood test

Compared: live screenshots (not committed) vs cards.png and bar-active.png. Filled
through a temporary IPC hook (not committed) that inserts rows into
`Notifications.list`, because Alex's current daemon owns
org.freedesktop.Notifications (the dev shell logs that it can't register; expected
until #32).
Matches: empty state (mail glyph in `outline`, "All caught up"); items with glyph, app
name, age, two-line body with ellipsis, rules between items, "Clear all" bottom-right;
badge `3`, then `9+`; Clear all empties the card and hides the badge.
Flood: 23 items → the list shows about 5 and scrolls; the card's height stays put.
Differences: the empty state's bottom space is ≈ 9 px more than the mockup (one
`emptyStatePadding` for both sides). Not tested live: hover-dismiss (no pointer
control; NotificationItem's own behaviour from #8) and real notifications (#32).

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs).

**Why / decision:** Agent decisions, Alex to confirm: the new tokens
(`notificationVisible`, `notificationClearGap`, `iconEmpty`, `emptyStatePadding`,
`emptyStateGap`, measured); the item line is the summary, then ": " and the body when
both are set; the badge ring uses `scrim` (the colour behind the mail pill); a second
click on the mail pill closes the card.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
