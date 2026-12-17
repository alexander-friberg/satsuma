# #95 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshots of every card (power, volume, brightness, Wi-Fi,
Bluetooth, battery, notifications) and the launcher, opened by key over the active bar (not
committed: Alex's desktop behind) vs card-components.png and cards.png.
Matches: glass card with hairline, shadow, 14 / 600 title, separator, close `x`;
toggles; capsule sliders with the icon inside the fill; fill-based rows; the power
card's keyboard cursor on Lock.
Intentional differences until #96: card bodies still use v1 layouts and text sizes
("Mute" at 18, "Output" / "Power profile" labels, the battery card's big glyph and
profile tiles, no chips or checks yet).
Launcher (opened by IPC, closed again): glass card with the v2 search pill (44,
fill, hairline, muted glyph), 32 px rows with 14 px plain icons, and the cursor
plate on the first result while the search field keeps focus. It is built on Card,
so until #99 it has the card's values, not the launcher's (spec §8): radius 16 (not
20), padding 16 (not 12), `shadowCard` (not `shadowLauncher`), 32 px rows with
plain icons (not 40 with 28 px app chips).
Not checked live: the Wi-Fi password field (SearchField `inCard`). It opens only by
clicking a secured network, which there is no IPC for, and I didn't drive the
pointer on Alex's session. Its v2 look is the launcher's field with radius
`radiusRow`; #96 checks it with the Wi-Fi card.
Also until #96: the battery card's health is still `Slider readOnly` (now a 26 px
capsule; #96 swaps in Meter).
Also until #96: the notification card's compact "Clear all" pill draws its glyph at
`iconRow`, now 14 (it becomes a text button there); lists that aren't focused show
no cursor, so the active output / network is marked by its status text only.

## 2026-12-17 — decisions

**What happened:** Built the parts in place (same file names where the role is
the same), so the cards keep working and #96 only changes layouts.

**Why / decision (agent decisions):**
- The card shadow (RectangularShadow) sits behind the translucent glass, so it
  darkens the card a little; a CSS box-shadow wouldn't. Kept: the card reads as
  in the mockup.
- RowList's cursor shows only while the list has keyboard focus (or
  `cursorVisible`): the mockups show a fill on Power's Lock (focused) but none on
  the active sound output or network, whose state is the check / chip.
- Title-row gap `cardControlGap` 16 → 8 (not on the sheet; fits the 24 row).
- Close `x` at `iconClose` 14 in `textSecondary` (Alex kept the `x`; the mockups
  don't draw it): the same as the tile's dismiss `x`.
- Search field: `searchGap` 10 and the caret 2 × 20 aren't on the sheet; picked on
  the 4 px grid for the 18 px input.

**Follow-up:** #96 (card layouts, Meter and SegmentedControl in the battery card,
ProfileTile / SelectOutline removal)
