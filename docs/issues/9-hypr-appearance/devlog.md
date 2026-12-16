# #9 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — Alex's answers and the plan

**What happened:** §6 Q4 and Q8 were never asked on this issue, and every `ready`
issue waited on it (#20, #23 → cards). Asked them with proposals; Alex replied "Ok".
Recorded on the issue, in tokens.md (`gapsOutTop/Bottom/Side`), Theme.qml and §6.

The wiki site wouldn't render page bodies for the fetch tool, so the syntax comes from
the wiki's source at the commit matching the 0.57.2 release date (hyprland-wiki
`32b4f02`), the installed stubs (`/usr/share/hypr/stubs/hl.meta.lua`) and Alex's own
working 0.57.2 config, which uses the same calls (`hl.curve` bezier points,
`hl.animation` with `bezier =`, `hl.layer_rule` with `blur` / `ignore_alpha`).

**Why / decision:** Agent decisions (Alex to confirm): animation mapping and
`popin 92%` (= `scaleCardOpen`, windows open like cards); `no_anim` on `satsuma-*`
layers (the shell animates them; Alex's `layersOut` is linear, rule 1.3);
`rounding_power` left at Alex's 6 (no token).

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
