# #146 — devlog

Newest entry first.

---

## 2026-12-18 — review: the v2 spec still said top 20

**What happened:** the Workspace dots row in `v2/README.md` still had the old position.

**Why / decision:** updated, as #123 did for the status row.

## 2026-12-18 — visual check

Compared: the top strip of the live shell (`grim -g`, scale 1.6) before and after. No
mockup: Alex's request replaces the mockup's height.
Measured in physical px: the capsule's centre was at 38.5 and is now at 30.5. The middle
is 30.4 (19 logical px).
Matches: window positions are the same before and after.
Not checked: the open active state, where the dots use the same position; a click on a
dot; an inactive dot (only one workspace was in use); other scales.
Not committed: the captures (Alex's desktop).

## 2026-12-18 — only the dots move

**What happened:** the dots sat at `marginTop` 20, at the bottom of the reserved strip, so
the window gap below it made them look low.

**Why / decision:** same approach as #123: the middle is derived from `reservedTop` and the
window gap. `marginTop` stays 20, because it also makes `reservedTop`, and changing that
would move every window. #123's known limit applies here too: with mixed monitor scales
the row can be a few px off.
