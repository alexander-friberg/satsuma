# #20 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — answers, size decision, new tokens

**What happened:** Alex's answers on this issue ("Ok to both"): no built-in keybind,
IPC `toggleOverlay` only (§6 Q1); `wallpaperDim` starts at 40% (§6 Q5). In chat Alex
chose to keep tokens in logical px, so at scale 1.6 the shell is 1.6× the mockup.

**Why / decision:** Six layout values the mockup shows weren't tokens; added from the
mockup / bar-active.md as agent decisions (plan → New tokens), Alex to confirm.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
