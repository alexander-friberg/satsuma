# #18 — feat(bar): bar surfaces and compact status

Issue: https://github.com/alexander-friberg/satsuma/issues/18
Branch: `feat/18-bar-surfaces`

## Goal

The always-on shell surface: a layer `satsuma-bar` on every monitor with the
compact status (clock, small battery, Wi-Fi) bottom-left; on the primary monitor
also the arc peek and chevron (no behavior yet).

## References

- Design doc sections: §3.1 (states), §3.6 (multiple monitors), §1.2 (outline in
  the bar), §4.3 (architecture)
- Mockup files: `bar-inactive.md` (compact status, pull-up hint, other monitors),
  `bar-active.md` (the arc: chord 600, rise 80)
- Tokens used: `marginX`, `fontFamily`, `fontClockSmall`, `text`, `batterySmall`,
  `batteryLow`, `iconBar`, `iconRow`… (`zap` at `batterySmallHeight`), `arcWidth`, `arcHeight`,
  `arcPeekWidth`, `stroke`, `outlineInBar`, `chevronWidth` / `chevronHeight`.
  **New (measured from bar-inactive.png):** `batteryFill` (→ `dotActive`),
  `statusBottom` 34, `statusGap` 24, `chevronArcGap` 10, `batteryStroke` 3,
  `batteryRadius` 5, `batteryInset` 4, `batterySegmentGap` 3, `batterySegments` 6,
  `batteryNubWidth` 3, `batteryNubHeight` 8, `batteryNubGap` 6.
- Mockups to compare (for `visual-check`): `bar-inactive.png` (bottom strip)

## Approach

1. Tokens in `tokens.md` and `Theme.qml` (above). Lucide `wifi-high`, `wifi-low`,
   `wifi-zero`, `wifi-off` vendored from the pinned 1.87.0 release (same as the rest).
2. `components/BatteryGlyph.qml`: body outline in `text`, charge segments (fill by
   1/segments, `batteryLow` when low), detached round nub. Reusable for the large
   battery later (#20 / #29) by size and `segments`.
3. `components/Arc.qml`: the launcher arc as a circular arc through the chord ends
   and apex; `riseAt(w)` gives the peek height.
4. `modules/CompactStatus.qml`: clock `HH:mm` (SystemClock, minute precision),
   battery (hidden without one) + a `zap` while charging, Wi-Fi glyph by level
   (hidden without hardware; `wifi-off` when off or disconnected).
5. `modules/ArcPeek.qml`: the arc lowered so `arcPeekWidth` shows above the edge;
   chevron `chevronArcGap` above the apex.
6. `modules/Bar.qml`: `Variants` over `Quickshell.screens`, a `PanelWindow` per
   monitor, namespace `satsuma-bar`, layer Top, anchored bottom/left/right,
   transparent, no exclusive zone (design doc §6 Q8: gaps_out), empty input mask
   (nothing to click yet). Arc peek on `Workspaces.isPrimary(screen)` only.
7. `shell.qml`: add `Bar {}`.

## New dependencies

None (four more Lucide icons from the already vendored release).

## Edge cases to test

- No battery: battery hidden (binding on `Battery.present`, tested in #11 with fakes).
- Battery low / charging / empty; Wi-Fi levels, off, disconnected; no Wi-Fi hardware: hidden.
- Monitor scale ≠ 1: Alex's eDP-1 is 1.6 (1200 × 675 logical).
- Other monitors: no arc peek.

## Open questions

Needs Alex (not blocking this PR):
1. **Scale.** Tokens are logical px. At scale 1.6 the logical screen is 1200 × 675, so
   the bar is 1.6× larger relative to the screen than in the 1920 × 1080 mockup (the
   arc peek covers 35% of the width instead of 22%). Keep as is (Hyprland's scale
   decides), or scale the shell (e.g. a Config factor)?

Agent decisions (Alex's standing instruction, 2026-12-16):
1. Small battery has 6 segments as drawn in bar-inactive.png (cards.md's 4
   segments are for the large battery).
2. Charging: a Lucide `zap` (28) after the battery, not inside it, so the charge
   stays readable.
3. Wi-Fi levels: ≥ 75% `wifi`, ≥ 50% `wifi-high`, ≥ 25% `wifi-low`, else `wifi-zero`.
   Hidden without Wi-Fi hardware.
4. Chevron in `outlineInBar` as `Chevron.qml` draws it (tokens: chevrons are
   outline-colored), though bar-inactive.png shows it white.
5. The surface takes no input and reserves no space for now.
6. qmllint's `PanelWindow` "uncreatable" warning is a false positive (Quickshell's
   type info); silenced on that one line with a comment.
