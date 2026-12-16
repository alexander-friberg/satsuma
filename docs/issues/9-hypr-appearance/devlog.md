# #9 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — visual check

Compared: live screen (one kitty window, Noctalia bar still running) vs
bar-inactive.png. Screenshot not committed: it showed Alex's terminal session.
Matches: rounding 56 on the window, gaps 16, `configerrors` empty, `getoption`:
border_size 6, rounding 56, gaps_out 16 16 16 16. The window starts at y = 50
because Noctalia's bar reserves its strip: the same mechanism #59 gives Satsuma's bar.
Differences:
- No border on the single window: Alex's own "lone tiled window" rules (`w[tv1]`,
  `f[1]`). Intentional / Alex's config; flagged on #9 and in the PR.
- Size: tokens are logical px, and this screen is 1920×1080 at scale 1.6, so the
  rounding is ~90 physical px against ~56 in the mockup (which is 1920×1080 at scale
  1). That's how tokens.md defines sizes ("scale with each monitor's scale factor");
  the whole shell will look 1.6× the mockup here. Needs Alex (flagged in the PR,
  not a blocker for this issue).

## 2026-12-16 — gaps: 88 / 24 → 16, bar reserves its own space

**What happened:** Alex loaded the module (`pcall(require, …)` at the end of
`hyprland.lua`) and found windows far too short: 88 + 88 logical px is about a quarter
of 675 (1080 / 1.6), and the Satsuma bar isn't even running yet.

**Why / decision:** Asked Alex with options; chosen: `gapsOut` 16 on all sides, and
the bar's surfaces reserve their space with a layer-shell exclusive zone (#59), so
windows only make room while the bar runs. tokens.md / Theme: `gapsOutTop/Bottom/Side`
→ `gapsOut`; design doc §3.2, §4.5 and §6 Q8 updated. Reloaded (Alex approved the
prompt): `configerrors` empty, gaps_out 16 16 16 16.

**Follow-up:** #59

## 2026-12-16 — module written, dry run

**What happened:** `hypr/satsuma.lua` passes `luac -p`. Dry run with `lua` and
stubbed `hl.config/curve/animation/layer_rule` printing their arguments: border 6,
gaps top 88, rounding 56, both curves, 10 animation leaves with the planned
curve/speed/style, the two layer rules. Command:
`lua -e 'hl={config=function(t) print(...) end, …}' hypr/satsuma.lua`.
`ignore_alpha = 0` on the overlay: blur skips only fully transparent pixels (wiki:
"ignore pixels with an opacity equal or lower to this").

**Why / decision:** Not loaded in the live session yet: that needs one line in
Alex's `hyprland.lua` and a reload (S5).

**Follow-up:** none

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
