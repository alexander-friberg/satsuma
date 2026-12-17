# #21 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — plan, Alex's app list, new tokens

**What happened:** Alex answered §6 Q3 on #21 (recorded there): the five slots are
config variables (firefox, kitty, thunar, spotify, settings placeholder). The arc's
icon placement isn't fully specified ("about 40 px above", "equal angle steps");
bar-active.png measures icon centres 42–66 above the stroke and the outer slots at
≈ 24°.

**Why / decision:** Agent decisions (Alex to confirm): `arcIconOffset` 56,
`arcIconStep` 12°; `arcIconLift` 8 and `arcIconDelay` 60 ms come from bar-active.md.
Spotify's desktop id here is `spotify-launcher`.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
