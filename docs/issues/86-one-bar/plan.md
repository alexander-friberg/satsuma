# #86 — refactor(bar): one bar that changes with the state

Issue: https://github.com/alexander-friberg/satsuma/issues/86
Branch: `refactor/86-one-bar`

## Goal

One bar (Alex, #86): the active state opens out of the regular bar, and the bar's
elements change in place: the compact clock grows into the large clock, the pills
appear, the battery stays the same glyph (#84). No second copy of the bar on top.

## References

- Issue #86; design doc §3.1, §3.6, §4.4; bar-inactive.md; bar-active.md (Layout,
  Transition); #20 (overlay), #59 (exclusive zone), #83 (full-screen blur), #84.
- Tokens used (all existing): `marginX`, `marginBottom`, `pillHeight`,
  `statusBottom`, `statusGap`, `batterySmallWidth/Height`, `fontClockSmall/Large`,
  `arcBottom`, `arcHeight`, `arcPeekWidth`, `stroke`, `barSlide`, `reservedTop`,
  `reservedBottom`, `grid`, `durFast`, `durNormal`, `easeEnter/Exit`, `overshoot`.
- Mockups: bar-inactive.png, bar-active.png (both states must look as before).

## Approach

Surfaces after the change:

| Surface | Layer | Holds |
|---|---|---|
| `satsuma-bar` | Top; Overlay while the active state is up | The one bar: compact status, clock, battery, arc, launcher icons, chevron, pills |
| `satsuma-overlay` | Top, primary, only while up | Dim + scrim (blurred by Hyprland), Esc, click on the strip under the dots |

1. New `BarScene.qml`: the bar's content and its two states. One clock (scaled
   from the large size, as the overlay did), one battery glyph and one arc that move
   between the compact places and the active ones; ActiveBar's pills fade and slide
   in; background click closes while active.
2. CompactStatus: the clock and battery become slots (layout only); bolt and Wi-Fi
   fade out on this monitor's active state (before: on every monitor).
3. ArcPeek: its arc is geometry only; the bar draws the moving arc.
4. ActiveBar / QuickSettings: the battery glyph leaves ActiveBar (its click area
   stays); cards are placed through a screen-sized item, since the bar surface is
   bottom-anchored, not full screen.
5. Bar.qml: on the primary monitor `satsuma-bar` is screen-high below the dots
   (same exclusive zone); mask = peek (+ edge strip) inactive, everything while up;
   layer switches to Overlay while up (checked: Quickshell moves the surface live;
   cards map later, so they stay above it).
6. Overlay.qml: backdrop only.
7. Docs: design doc §3.1, bar-active.md (one bar, transition step 4).

## New dependencies

None.

## Edge cases to test

- Open / close by IPC; card by key lands on its pill; Esc and empty click close;
  transitions run in both directions; secondary monitors keep compact status only
  (their bolt and Wi-Fi no longer fade when the primary opens).
- No battery: the slot hides, the mail pill keeps its place (ActiveBar slot).

## Open questions

None. Agent decisions are in the devlog.
