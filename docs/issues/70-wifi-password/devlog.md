# #70 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check after the radius fix

Compared: live screenshot (not committed) vs cards.png (Wi-Fi), with the same
temporary edit (not committed) opening the field under the first secured, unsaved
network.
Matches: the field now has the `radiusCard` corners of the rows around it, with the
`lock` glyph, "Password" placeholder and caret; the rows' strength glyphs and locks
(a first shot was taken before the icons had loaded). This replaces the pill shape
described in the first visual check below.

## 2026-12-17 — review: inner radius rule

**What happened:** Reviewer FAIL: the field was the full pill inside the card, which
§1.1 allows only for the launcher's search field; Alex's "ok" covered the field's
look, not a change to that principle.

**Why / decision:** SearchField gets `inCard`: `radiusCard` in a card body, so the rule
and the docs stay as they are. Also from the review: the list scrolls the opened
field into view, and ↑/↓ do nothing in the field (stated in components-extended.md).

**Follow-up:** none

## 2026-12-17 — visual check

Compared: live screenshot (not committed: network names) vs cards.png (Wi-Fi) and the
launcher's search field, with a temporary edit (not committed) that opened the field
under the first secured, unsaved network.
Matches (before the radius fix): the field under its row, `rowSpacing` below it, the
pill outline with the `lock` glyph, "Password" placeholder and the caret; the next rows moved down; the
selection outline stayed on the connected network.
Not tested live: typing a password and joining (it would join a neighbour's network
or need Alex's password), the failure path. `connectWithPsk` and `connectionFailed`
come from Quickshell's qmltypes.

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs). The
service's Instantiator needed `pragma ComponentBehavior: Bound` for qmllint.

**Why / decision:** Alex answered Q1 and Q2 in chat ("Q1 and Q2 ok"), recorded on the
issue. Agent decisions, Alex to confirm: failure texts "Wrong password" (no secrets, auth
timeout, client failed / disconnected), "Network lost", "Couldn't connect"; Esc
closes the field before the card.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
