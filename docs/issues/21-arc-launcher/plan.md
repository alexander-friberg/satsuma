# #21 — feat(bar): arc launcher

Issue: https://github.com/alexander-friberg/satsuma/issues/21
Branch: `feat/21-arc-launcher`

## Goal

Five app icons above the arc in the active state: they rise in one by one when it
opens, lift and grow on hover, and a click launches the app and closes the overlay.
The apps come from `shell/config/`, so changing an app needs no code change.

## References

- Design doc §1.3, §3.1, §4.3; §6 Q3 (answered by Alex on #21, recorded there)
- Mockups: `docs/design/bar-active.md` → Arc launcher, Transition step 3
- Alex on #21: slots left → right are variables `browser` = firefox, `terminal` =
  kitty, `filebrowser` = thunar, `musicplayer` = spotify, `settings` = placeholder.
  Desktop ids on this machine: `firefox`, `kitty`, `thunar`, `spotify-launcher`.
- Tokens used: `iconLauncher`, `text`, `arcWidth`, `arcHeight`, `stroke`,
  `scaleHoverGlyph` (1.1), `durFast`, `stagger`, `easeEnter`/`overshoot`, `easeExit`,
  `opacityDisabled`.
- **New tokens** (agent decisions, Alex to confirm):
  - `arcIconOffset` 56: arc stroke centre → icon centre, along the arc's normal.
    bar-active.md says "about 40 px above it"; icon centres measure 42–66 above the
    stroke in bar-active.png; grid.
  - `arcIconStep` 12 (degrees): angle between neighbouring slots (equal steps; the
    outer slots sit at ±24°, measured ≈ 24°, near the chord ends at ±30°).
  - `arcIconLift` 8: hover lift along the normal (bar-active.md).
  - `arcIconDelay` 60 ms: open delay before the first icon rises (bar-active.md step
    3); 0 with `reducedMotion`, like every duration.
- Mockups to compare: `bar-active.png`

## Approach

1. Tokens + plan (this commit): tokens.md, Theme.qml; §6 Q3 marked decided.
2. `shell/config/Config.qml`: `browser`, `terminal`, `filebrowser`, `musicplayer`,
   `settings` (desktop ids; `settings` empty for now) and `launcherApps`: the five
   slots `{ icon, app }` in order (`globe`, `terminal`, `folder`, `music`,
   `settings`).
3. `shell/modules/ArcLauncher.qml`: a `Repeater` over `Config.launcherApps`. Slot
   `i` sits at angle `(i − (n − 1) / 2) × arcIconStep` on a circle of radius
   `arc radius + rise × arcIconOffset (+ arcIconLift when hovered)` around the arc's
   centre, so it follows the arc while the arc rises. `rise` 0 → 1 on open after
   `arcIconDelay + i × stagger`, `durFast`, `easeEnter`; on close all together,
   `durFast`, `easeExit` (one Transition per direction, as in Pill). Opacity follows
   `rise`. Hover: lift and `scaleHoverGlyph`, `durFast`. Click: `Apps.launch(id)`,
   then `ShellState.close()`. An empty app id: the icon shows at `opacityDisabled`
   and does nothing.
4. `Overlay.qml`: place `ArcLauncher` on the arc.
5. Lint, live run, visual check vs bar-active.png.

## New dependencies

None.

## Edge cases to test

- Total open ≤ `durMax`: 60 + 4 × 30 + 150 = 330 ms.
- reducedMotion: icons appear and leave at once.
- Changing an app in Config changes the arc without code changes.
- Empty `settings`: disabled look, click does nothing, overlay stays open.
- Missing desktop id (app not installed): click does nothing, overlay stays open.
- Clicks between icons still close the overlay (empty space).

## Open questions

None blocking. Agent decisions above to confirm in the PR.
