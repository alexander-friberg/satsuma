# #20 — feat(bar): active state overlay and transition

Issue: https://github.com/alexander-friberg/satsuma/issues/20
Branch: `feat/20-active-overlay`

## Goal

Pulling the bar up opens the active state on the primary monitor: blur + dim + bottom
scrim, the full bar layout (large battery, mail, arc with large clock, quick settings,
power), and the transition from bar-active.md. Esc / empty click closes it; IPC
`satsuma toggleOverlay` toggles it.

## References

- Design doc: §1 (1.3 motion), §3.1 (states), §3.6 (primary monitor), §4.3, §4.4,
  §4.5 (overlay blur, #9), §6 Q1 + Q5 (answered by Alex on #20: "Ok to both")
- Mockups: `docs/design/bar-active.md`, `bar-inactive.md`
- Shell size: one design px = one physical px (Alex, 2026-12-17, replacing "keep
  1.6×"): `scripts/run-shell.sh` launches with `QT_SCALE_FACTOR` = 1 / monitor scale;
  design doc §1.5, tokens.md header and the quickshell-qml skill say so.
- Tokens used: `wallpaperDim`, `scrim`, `outlineInBar`, `text`, `stroke`, `marginX`,
  `marginBottom`, `pillHeight`, `pillWideWidth`, `pillNarrowWidth`,
  `batteryLargeWidth/Height`, `batterySmallHeight`, `statusBottom`, `arcWidth`,
  `arcHeight`, `arcPeekWidth`, `chevronArcGap`, `fontClockSmall`, `fontClockLarge`,
  `iconBar`, `durFast`, `durNormal`, `durMax`, `easeEnter`/`overshoot`, `easeExit`,
  `grid`.
- **New tokens** (measured from bar-active.png / given in bar-active.md; agent
  decisions, Alex to confirm):
  - `gapBatteryMail` 72: large battery's right edge → mail pill (bar-active.md "about
    72"; mockup 180 → 252).
  - `gapPills` 32: quick-settings pill → power pill (mockup 34, grid).
  - `arcBottom` 120: screen bottom → the arc's chord ends, stroke centre, active
    state (mockup ≈ 118, grid).
  - `barSlide` 16: active bar elements slide up this far (bar-active.md step 4).
  - `scrimHeight` 240: height of the bottom scrim gradient (not in the mockup notes;
    covers the arc and pills, grid).
  - `batteryLargeSegments` 4 (bar-active.md: "four white segments").
- Mockups to compare: `bar-active.png` (open state), `bar-inactive.png` (closed state
  unchanged).

## Approach

1. Tokens + plan (this commit): new tokens in tokens.md and Theme.qml; §6 Q1 and Q5
   marked decided.
2. `shell/services/ShellState.qml` (singleton; in `services/` because qmllint doesn't
   resolve a singleton used from its own folder): `active`, `open()`, `close()`,
   `toggle()`. Modules read it; no visuals.
3. `shell/shell.qml`: `IpcHandler { target: "satsuma"; function toggleOverlay(): void }`
   calling `ShellState.toggle()`. Then `Overlay {}`.
4. `shell/modules/Overlay.qml`: per screen via `Variants`, only on the primary
   (`Workspaces.isPrimary`). `PanelWindow`, all four anchors, namespace
   `satsuma-overlay` (blur rule from #9), layer `Top` (the dots surface moves to
   `Overlay` so the dots show above it in both states), `ExclusionMode.Ignore`,
   keyboard focus `Exclusive` while active (Esc). Mapped while active or while the
   close animation runs (`visible: active || closing`). Contents:
   - dim (`wallpaperDim`) and scrim (`scrimHeight`, transparent → `scrim`), opacity
     0 → 1, `durNormal`;
   - full-screen `MouseArea` behind the bar: click on empty area closes; `Esc` closes;
   - `Arc` (full): from the peek position (same y as ArcPeek) up to `arcBottom`,
     `durNormal`;
   - large clock: starts at the compact clock's place and size (`fontClockSmall`,
     x `marginX`), moves to centre under the arc on the bottom line and scales to
     `fontClockLarge`, `durNormal`;
   - `ActiveBar.qml` (new module): left `BatteryGlyph` large (`batteryLargeSegments`,
     hidden without a battery) + mail `Pill` (`mail`); right quick-settings `Pill`
     wide with `bluetooth`, `wifi`, `volume-2`, `sun` (static until #22) + power
     `Pill` (`power`). Fade in and slide up `barSlide`, `durNormal`. Clicks do
     nothing yet (#22, #24, #29, #30).
   Opening uses `easeEnter` (overshoot), closing `easeExit`, all together, nothing
   over `durNormal` (≤ `durMax`). Arc icons and their stagger are #21.
5. `BatteryGlyph`: a `segments` property already exists; large size passes
   `Theme.batteryLargeSegments` and the large size. Stroke/inset stay the measured
   small values unless the visual check says otherwise.
6. `Bar.qml` / `ArcPeek.qml` / `CompactStatus.qml`: chevron and arc peek are
   clickable on the primary (mask includes them) → `ShellState.open()`. While active:
   compact clock and arc peek hide at once (the overlay's copies take over in the
   same place), battery / Wi-Fi and chevron fade out (`durFast`, `easeExit`).
   `Config.revealOnEdgeHover`: when true, a bottom strip `grid` high opens it on hover.
7. `hypr/satsuma.lua`: one layer rule per layer (the overlay got no blur while it
   matched both the no-anim and the blur rule).
8. Lint, run the dev shell, `qs ipc call satsuma toggleOverlay`, visual check against
   bar-active.png and bar-inactive.png, devlog.

## New dependencies

None.

## Edge cases to test

- reducedMotion: open/close instant, no stuck half states.
- Toggle quickly twice (open → close mid-animation → open): ends in the right state,
  overlay unmapped when closed.
- Esc and empty-click close; clicks on pills don't close.
- No battery: large battery hidden, layout unchanged otherwise.
- Second monitor: no overlay there; dots + compact status unchanged.
- Inactive state looks exactly as before (bar-inactive.png).
- Transition total ≤ `durMax` (`durNormal` 250).
- qs reload while open: comes back closed.

## Open questions

None blocking. Agent decisions to confirm in the PR: the six new tokens above, and
static quick-settings icons until #22.
