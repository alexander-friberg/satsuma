# #97 — feat(bar): v2 inactive bar

Issue: https://github.com/alexander-friberg/satsuma/issues/97
Branch: `feat/97-v2-inactive-bar`

## Goal

The inactive bar of v2 spec §3 / v2/bar-inactive.png: a small status row on the
active pills' line, a floating arc peek that grows on hover, a thin chevron, and
8 px workspace dots with a capsule for the active one.

## References

- docs/design/v2/README.md §3 (and §5 for the arc's growth), v2/bar-inactive.png;
  bar-inactive.md; design doc §3.1–3.2.
- Tokens: new `arcStroke`, `arcPeek*` (chord, rise, baseline, colours, hover, hit
  area), `chevronStroke`, `chevronColor`, `statusX`, `statusHeight`, `iconStatus`,
  `batteryBar*`, `dotActiveWidth`; changed `dotActive` / `dotInactive`, `marginTop`
  20, `dotSize` 8, `dotPitch` 16, `chevronWidth` 14, `chevronHeight` 6,
  `chevronArcGap` 8, `statusBottom` 28, `statusGap` 14, `fontClockSmall` 15,
  `reservedBottom` (= `statusBottom` + `statusHeight`); removed `arcPeekWidth`,
  `batteryFill` and the v1 segment battery tokens. Status row measured on the
  mockup (battery body 22 × 11, nub 1.5 × 4 at gap 1, items ~14 apart).
- Mockups to compare: v2/bar-inactive.png.

## Approach

1. Tokens (tokens.md ↔ Theme.qml).
2. Arc: `strokeWidth` (`arcStroke` 2). BarScene: the arc rests as the peek (chord
   160, rise 12, baseline 16, white .55), grows on hover (state `peekHover`, durFast
   OutBack) and into the v1 active arc (chord / rise / y / colour animate; the v2
   active arc and sequence are #98).
3. ArcPeek: the 240 × 56 hover/click area and the chevron (14 × 6, 1.75, .70), lifted
   while the area is hovered. Chevron: `color`, `strokeWidth`, `lifted`.
4. Status: CompactStatus at `statusX`, 15 px items `statusGap` apart, clock 15 / 500;
   the battery becomes `BatteryIcon` (from #96) at the bar's geometry; BatteryGlyph
   removed. In the v1 active bar the glyph scales up to `batterySmall` (until #98).
   `shadowText` through a new `TextShadow.qml` layer effect.
5. Dots: Dot is a capsule while active (width animates); WorkspaceDots lays the
   dots out around it.
6. Docs: bar-inactive.md, bar-active.md battery line, design doc §5 table row.

## New dependencies

None.

## Edge cases to test

- Reload clean; lint clean; inactive screenshot vs mockup.
- Active state opens and closes: the arc grows from the peek and back, the battery
  moves and scales, the clock grows.
- Workspace switch: capsule moves (the dots after it slide).
- No battery: the battery slot and glyph hide (unchanged logic).

## Open questions

None.
