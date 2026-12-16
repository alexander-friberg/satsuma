# #7 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — Alex's answers, tokens

**What happened:** Alex answered in the Claude Code chat on 2026-12-16 (quoted on the
issue by the agent): yes to all six tokens, (a) one
sliding selection outline per list, the same 50% hover on tiles, and launcher row
sizes left to #31. Added `rowPadding`, `rowGap`, `rowSpacing`, `rowCardInset`,
`tileGap` and `opacityHover` to tokens.md and Theme.qml, and updated
components-extended.md (List row, Profile tile).

**Why / decision:** Plan and tokens go into one commit through one review, to
save reviewer tokens. This was the agent's proposal, and Alex approved it in the same chat
answer (the reviewer change itself is #40).

**Follow-up:** #31 (launcher row label 20 / icon ≈ 32)

## 2026-12-16 — plan and questions

**What happened:** Measured cards.png, components-extended.png and
context-launcher.png per pixel (numbers in plan.md). Six tokens are missing, and the
selection model, tile hover and launcher row size are open. Asked on the issue.

**Why / decision:** The plan isn't committed yet. It will change with the answers,
so it goes through the reviewer once, after them (this saves a review run).

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
