# #2 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — Alex's answers to the plan questions

**What happened:** asked on the issue (S1) before implementing.

**Why / decision:**
- Theme may import `qs.config` (only Config, for `reducedMotion`). Recorded in
  design doc §4.3.3 and the `quickshell-qml` skill's import table.
- `radiusPill` / `radiusSwitch` become Theme functions
  (`radiusPill(height)`, `radiusSwitch(size)`).
- `stagger` → 0 under `reducedMotion`: not asked, tokens.md already says every
  duration in the Motion table is treated as 0 (reviewer pointed this out).
- Alex asked for a follow-up issue for the Qt 5 `qmllint` problem from #1: added
  `docs/backlog/33-qmllint-qt6.md` and created it with `scripts/create-issues.sh`.

**Follow-up:** #34

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
