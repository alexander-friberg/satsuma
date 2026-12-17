# #114 — feat(bar): charging bolt inside the battery glyph

Issue: https://github.com/alexander-friberg/satsuma/issues/114
Branch: `feat/114-bolt-in-battery`

## Goal

While charging, the bolt is drawn over the battery glyph, centred on its body, like a
phone's status bar (Alex: "inside the battery"). Nothing sits next to the battery any
more.

## References

- Design doc sections: §1.1–1.2 (components, coloring), §4.3 architecture rules
- Mockup files: `docs/design/bar-inactive.md` (status row), `cards.md` (battery card),
  `bar-active.md` (open sequence)
- Tokens used: `onFill`, `textPrimary`, the `batteryBar*` / `batteryCard*` glyph
  tokens; new `batteryBarBolt` 10, `batteryCardBolt` 13, `batteryBoltStroke` 1
  (agent decisions, tokens.md)
- Mockups to compare: none show a charging glyph. Live region capture of the status row
  and the active battery pill while charging.

## Approach

1. `Icon.qml`: `filled` property, so the SVG's `fill="none"` becomes the icon's colour
   (a solid glyph).
2. `BatteryIcon.qml`: `charging` and `boltSize`. A solid `zap` centred on the body,
   split at the fill bar's right edge: `onFill` over the fill, `textPrimary` beside it.
   It follows the fill's width animation.
3. Users: BarScene's status battery and ActiveBar's battery pill (`batteryBarBolt`),
   BatteryCard (default `batteryCardBolt`). The separate bolt goes from CompactStatus
   (and its fade) and from BatteryCard.
4. Theme + tokens.md; bar-inactive.md, cards.md, bar-active.md.

## New dependencies

None.

## Edge cases to test

- Not charging: no bolt anywhere.
- Charge levels: low (bolt mostly `textPrimary`, `batteryLow` fill under the dark
  part), full (all `onFill`), 0 (all light).
- Inactive ↔ active: the status battery still fades out with its bolt; the pill's
  glyph shows its own.
- Text shadow on the status battery covers the bolt too (same layer).

## Open questions

None. Alex chose "inside the battery". Sizes and the pill and card scope are agent
decisions (devlog).
