# #21 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshot of the open arc (scripts/run-shell.sh; not committed, it
shows nothing personal but the clock, kept small) vs bar-active.png.
Matches: five icons in order globe, terminal, folder, music, settings at `iconLauncher`
in `text`; centre icon ≈ 55 px above the apex (mockup 53); symmetric, equal steps;
settings dimmed (`opacityDisabled`) because `Config.settings` is empty.
Differences: the outer two icons sit ≈ 13 px higher relative to the chord ends than in
the mockup (the mockup isn't on exact equal angles). Intentional: equal angle steps are
what bar-active.md asks for; tune `arcIconStep` / `arcIconOffset` if Alex prefers.
Not tested live: an actual click (it would start an app); `Apps.launch` is the same
call the launcher card uses. `reducedMotion` uses the same zeroed durations as #20.

## 2026-12-17 — implementation

**What happened:** `Config.qml` holds the five desktop ids and `launcherApps`;
`ArcLauncher.qml` places the slots on the arc's circle (follows the rising arc), rise
with `arcIconDelay + index × stagger`, hover lift + `scaleHoverGlyph` (easeEnter on,
easeExit off), close all together with easeExit. Lint clean.

**Why / decision:** Empty app id (the `settings` placeholder): the icon shows at
`opacityDisabled` and ignores clicks (agent decision, Alex to confirm). A click only
closes the overlay when the launch worked, so a missing app leaves it open.

**Follow-up:** none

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
