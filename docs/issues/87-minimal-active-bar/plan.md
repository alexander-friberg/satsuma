# #87 — feat(design): minimal active bar, thinner lines everywhere

Issue: https://github.com/alexander-friberg/satsuma/issues/87
Branch: `feat/87-minimal-active-bar`

## Goal

The active bar looks elegant and minimal rather than clunky (Alex, #87), and the
whole design uses one line weight, the regular bar's.

## References

- Issue #87: Q1 → ok (`stroke` 5 → 3 for every outline); Q2 → no screenshot round,
  the agent picks smaller, minimal sizes. Builds on #86 (one bar).
- tokens.md (Stroke, Component sizes, Typography, Icons); components.md,
  components-extended.md, bar-active.md, context-volume-card.md; design doc §1.4.
- Mockups: bar-active.png (sizes now deliberately smaller), cards.png (outlines).

## Tokens (all values on the 8 grid or matching an existing token)

| Token | Was | Now |
|---|---|---|
| `stroke` | 5 | 3 (= `batteryStroke`, the regular bar's) |
| `pillHeight` / `pillWideWidth` / `pillNarrowWidth` | 76 / 263 / 147 | 56 / 192 / 104 |
| `iconPill` (new) | `iconBar` 44 | 28 (= `iconRow`) |
| `iconLauncher` | 52 | 40 |
| `fontClockLarge` | 64 | 48 |
| `gapPills` | 32 | 40 (more air) |
| `pressedRing` | 52 | 40 (fits the 56 pill) |
| `badgeSize` / `badgeRing` / `fontBadge` | 32 / 5 / 16 | 24 / 3 / 14 |
| `badgeOffsetTop` / `badgeOffsetRight` | 10 / 6 | 8 / 4 |
| `switchGap` / `switchCompactGap` | 8 / 5 | 10 / 7: the discs keep their size (50 / 24) with the thinner outline |
| `searchHeight` (new) | `pillHeight` 76 | 76: launcher search and Wi-Fi password field unchanged |
| `fontClockLock` (new) | `fontClockLarge` 64 | 64: lock screen clock unchanged |

Unchanged on purpose: the compact status (`iconBar` 44, `fontClockSmall` 36,
battery), cards' sizes, `strokeFrame` 6 (Hyprland border; not in Q1's list).

## Approach

1. tokens.md + Theme.qml as above.
2. Pill and QuickSettings use `iconPill`; SearchField and WifiCard `searchHeight`;
   LockContent `fontClockLock`.
3. Docs: `stroke` 5 → 3 throughout the component docs (badge, switch, glyphs, rows); bar-active.md layout table
   and a "Minimal" note; components(-extended).md sizes; context-volume-card.md
   ring; design doc §1.4 sizes.

## New dependencies

None.

## Edge cases to test

- Both bar states, mid-transition, a card with the pressed ring, badge on mail;
  lock screen and launcher keep their sizes; the inactive bar only gets a thinner
  arc peek.

## Open questions

None (Q1, Q2 answered). `strokeFrame` left at 6: Alex to say if the window border
should go to 3 too.
