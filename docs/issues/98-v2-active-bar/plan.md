# #98 — feat(bar): v2 active bar and open sequence

Issue: https://github.com/alexander-friberg/satsuma/issues/98
Branch: `feat/98-v2-active-bar`

## Goal

The active bar and its open / close sequence of v2 spec §4–5 / v2/bar-active.png,
v2/arc-growth.png: the arc grown from the peek, icons with a hover circle and name
tag, the light clock with the date, four thin glass pills with text instead of a
badge, the segment pressed fill instead of the pressed ring, the v2 backdrop.

## References

- docs/design/v2/README.md §4, §5 (agent decisions there: dim black .38, mail count
  hidden at 0, quick-settings padding 4); bar-active.md, context-volume-card.md;
  design doc §3.1, §3.3.
- Tokens: changed `wallpaperDim`, `scrimHeight` 280, `marginX` 32, `pillHeight` 36,
  `gapPills` 8, `arcWidth` 560, `arcHeight` 70, `arcBottom` 80, `arcIconOffset` 38,
  `fontClockLarge` 44, `iconPill` 16, `iconLauncher` 24, `barSlide` 8,
  `arcIconDelay` 80; new `scrimBar`, `pill*Width`, `radiusBarPill`,
  `pillIconStroke`, `pillContentGap`, `quickSegment*`, `quickPadding`,
  `radiusQuickSegment`, `arcColor`, `arcIconSpacing`, `arcIconRise`, `arcIconHit`,
  `launcherIconStroke`, `nameTag*`, `clockBaselineBottom`, `dateBaselineBottom`;
  removed `marginBottom`, the v1 pill widths, `badge*`, `pressedRing*`,
  `fontBadge*`, `gapBatteryMail`, `arcIconStep`, `arcIconLift`, `batterySmall`,
  `scaleHover`, `scaleBadgePop`, `switchNeutral`.
- Mockups to compare: v2/bar-active.png, v2/context-volume-card.png.

## Approach

1. Tokens (tokens.md ↔ Theme.qml).
2. Pill.qml → the v2 bar pill (glass, icon + text). Badge.qml and PressedRing.qml
   removed (nothing else uses them). New HighlightPlate.qml and NameTag.qml.
3. ActiveBar: battery pill (BatteryIcon + %), mail pill (icon + count), quick
   settings, power; `marginX` 32, gap 8, on the status row's line.
4. QuickSettings: four 36 × 28 segments with the `fillPressed` plate (hover, press,
   open card); cards centre on their segment.
5. ArcLauncher: equal x steps, 38 above the arc at each x; centre-first pairs from
   80 ms; hover circle + name tag (`Apps.nameOf`); close in `durClose`.
6. BarScene: active arc 560 / 70 / y 1000 / .45; clock 44 / 300 at its baseline,
   date under it; the status battery fades out in place; close in `durClose`.
   CompactStatus and Overlay close in `durClose` too. Backdrop: `scrimBar`.
7. Docs: bar-active.md, context-volume-card.md, components(-extended).md, overview,
   design doc §3.3 / §1.4.

## New dependencies

None.

## Edge cases to test

- Reload clean; lint clean; active state vs bar-active.png; a card open (sound,
  clamped flush with the power pill, its segment lit).
- Close: everything back to the inactive bar.
- Mail count hidden at 0; battery pill hidden without a battery (logic).
- Keyboard-opened cards (#32) open on their segment.

## Open questions

None (the spec's agent decisions are confirmed by Alex, #93).
