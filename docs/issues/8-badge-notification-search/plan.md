# #8 — feat(components): Badge, NotificationItem and SearchField

Issue: https://github.com/alexander-friberg/satsuma/issues/8
Branch: `feat/8-badge-notification-search`

## Goal

The last three components of the second sheet: `Badge.qml` (unread count on a pill),
`NotificationItem.qml` (one notification with enter / dismiss motion) and
`SearchField.qml` (the launcher's full-pill text input).

## References

- Design doc sections: §1.1, §1.2, §1.3, §1.4, §3.3 (mail), §3.5 (launcher),
  §4.3.1–2
- Mockup files: `components-extended.md` → Badge, Search field, Notification item;
  `cards.md` (Notifications card); `context-launcher.md` (search field in the
  title slot)
- Tokens used: `badgeSize`, `fontBadge`, `fontBadgeWeight`, `switchNeutral`,
  `surface`, `radiusPill()`, `pillHeight`, `launcherWidth`, `cardPadding`,
  `stroke`, `outline`, `outlineInBar`, `strokeDivider`, `text`, `textMuted`,
  `fontFamily`, `fontWeight`, `fontSearch`, `fontLabel`, `fontSmall`, `fontTiny`,
  `iconCard`, `iconRow`, `rowGap`, `lucideStroke()`, `durFast`, `durNormal`,
  `easeEnter`, `overshoot`, `easeExit`, `opacityDisabled`, `scaleHoverGlyph`.
  **Added for this issue (agent decisions under Alex's standing instruction of
  2026-12-16, quoted on #8; Alex to confirm in the PR):** `badgePadding` 8,
  `badgeRing` 5, `badgeOffsetTop` 10, `badgeOffsetRight` 6, `scaleBadgePop` 1.15,
  `searchPadding` 28, `searchGap` 16, `caretWidth` 3, `caretHeight` 28,
  `caretBlink` 500 (0 under `reducedMotion`), `notificationGap` 16,
  `notificationLineGap` 4, `notificationSlide` 16, `notificationBodyLines` 2.
- Mockups to compare (for `visual-check`): `components-extended.png` (Badge,
  Search field, Notification item), `cards.png` (Notifications card items)

## Measurements (python3 + PIL, per pixel)

`components-extended.png`:
- **Badge:** disc 32 × 32 (217–248 × 504–535), `switchNeutral`, digit in `surface`.
  Host pill 147 × 76 (96–242 × 514–589). Badge top 10 above the pill's top, its right
  edge 6 past the pill's right edge (as the md says).
- **Search field:** 512 × 76 (704–1215 × 72–147), stroke 5, full pill. Search glyph
  centre 752.5 → a 32 box (`iconCard`) starts 27.5 inside the stroke (**28**, as the
  md says). Icon box → text ≈ 17 minus glyph bearing → **16**. Text cap 15 →
  `fontSearch` 22. Caret 28 tall, 3 wide (md), `text` colour.
  In context-launcher.png the field is 576 wide (672–1247) = `launcherWidth` − 2 ×
  `cardPadding`.
- **Notification item:** glyph box 28 starting at the column's left edge; app name
  `fontLabel` 18 at 16 after the glyph (= `rowGap`); age `textMuted` 14
  top-right; body `textMuted` 15 one line below (≈ 4 between the line boxes);
  dismiss `x` 14 px glyph (= Lucide `x` at `iconRow` 28) in `outline`, right of
  the age. Rule between items: 1 px, `outline`, full column width (512 / 340 in the
  card).

`cards.png`, Notifications card: content starts at `cardPadding` (no bleed, unlike
rows); rule at the full content width 340; item pitch ≈ 77.5. No dismiss `x` shown
(reached by hover, md).

## Approach

1. Tokens + docs, committed together with this plan (one review): the tokens above
   in `tokens.md` + `Theme.qml`; `components-extended.md` gets the decided values.
2. `components/Badge.qml`:
   - `count` in. Text `count > 9 ? "9+" : count`; hidden at 0.
   - Disc: height `badgeSize`, width `max(badgeSize, digits + 2 × badgePadding)`,
     radius `radiusPill(height)`, `switchNeutral`; digits `surface`, `fontBadge`,
     `fontBadgeWeight`.
   - Ring: a `badgeRing`-wide rim around the disc in `ringColor` (default
     `surface`; the owner sets the colour behind it). It cuts the badge out of the
     host's outline.
   - `host: Item` (a sibling): if set, the badge anchors its top `badgeOffsetTop`
     above and its right edge `badgeOffsetRight` past the host's top-right.
   - Motion (State + one Transition per direction): 0 → n: scale 0 → 1, `durFast`,
     `easeEnter`; n → 0: scale → 0, `easeExit`, then hidden. Count change while
     shown: pop 1 → `scaleBadgePop` (`easeEnter`, half of `durFast`) → 1
     (`easeExit`, other half).
3. `components/NotificationItem.qml`:
   - `icon` (Lucide name), `appName`, `age`, `body`, `last` (no rule below),
     `dismissOnHover` (true in the card: the x shows on hover; false on the sheet:
     always shown).
   - Row 1: glyph (`iconRow`) · app name (`fontLabel`, elides) · age (`textMuted`,
     `fontTiny`) · dismiss `IconButton` (`x`, `iconRow`, `outline`, component stroke; IconButton gets a `size` property, default `iconCard`; hover via a passive HoverHandler).
     Body: `textMuted`, `fontSmall`, wraps, `maximumLineCount`
     `notificationBodyLines`, `ElideRight`, under the app name, `notificationLineGap`
     below it.
   - Below the content, unless `last`: `notificationGap` + 1 px rule (`outline`,
     `strokeDivider`) + `notificationGap`.
   - Dismiss on hover: the x fades in (`easeEnter`) / out (`easeExit`), `durFast`,
     and the age moves left to make room by the same transition.
   - `enter()`: `reveal` 0 → 1, `durNormal`, `easeEnter`: height grows from 0 (so
     the items below shift down), content slides from −`notificationSlide` and fades
     in. `dismiss()`: `reveal` → 0, `durFast`, `easeExit`, then `dismissed()`.
     A click on the x calls `dismiss()`; `clicked()` for the rest of the item.
4. `components/SearchField.qml`:
   - Outline `Rectangle`: `pillHeight`, radius `radiusPill(height)` (the one
     exception to the inner radius rule), `stroke`, `outline`, no fill.
     `implicitWidth: launcherWidth − 2 × cardPadding`.
   - `search` glyph at `iconCard`, `searchPadding` inside the stroke; `TextInput`
     (`fontSearch`, `text`) `searchGap` after it; placeholder (default "Search
     apps") in `textMuted` while empty.
   - Caret: `cursorDelegate` `caretWidth` × `caretHeight`, `text` colour, blinking
     on/off every `caretBlink` ms (a step, not an animation); steady when
     `caretBlink` is 0 (`reducedMotion`). The blink restarts on typing.
   - Focus on show: `forceActiveFocus()` when it becomes visible (the launcher
     window grants keyboard focus, #31). Keys: ↑/↓ → `navigate(±1)`, Enter →
     `accepted()`, Esc → `cancelled()`. `text` is readable and settable.
   - Selection colours: `outline` / `text` (no new colour).
5. Preview in the scratchpad (`satsuma-preview` layer window): a narrow Pill with
   badges 3 and 12, the search field (empty, typed text), a Notifications card with
   three items (one long body). Visual check vs components-extended.png and
   cards.png. Headless tests: badge appear / pop / hide scale values over time,
   `9+`, NotificationItem enter / dismiss heights and `dismissed` signal, body line
   count, SearchField keys and signals, caret blink interval, `reducedMotion`.
6. qmllint (Qt 6) on every changed file; devlog entries.

## New dependencies

None.

## Edge cases to test

- Badge 0, 1, 9, 10, 99+; 0 → 5 → 0 quickly (hide while popping).
- Flood of notifications (DoD: 20+ in a few seconds): enter animations overlapping
  in a Column, heights stay right.
- Empty body; a body much longer than two lines; a very long app name.
- Dismiss twice / during enter.
- Search: typing, ↑/↓/Enter/Esc signals, focus when shown again, `reducedMotion`
  caret steady.
- Monitor scale 1.6.

## Open questions

None blocking. Decided by the agent under Alex's standing instruction ("only ask me
if it's crucial, otherwise make the most logical decision", 2026-12-16, quoted on
#8); listed in the PR for Alex to confirm:

1. The tokens above: the measured / md values, plus `notificationGap` 16 on the grid
   (measured pitch 77.5 gives ≈ 14) and `caretBlink` 0 under `reducedMotion` (steady
   caret).
2. Dismiss `x` at `iconRow` with the component-glyph stroke (5 px; the sheet's
   glyph measures ≈ 4).
3. Badge ring colour comes from the owner (default `surface`). Over the bar's
   scrim gradient a single colour can't match exactly; #24 (mail badge) decides
   whether a real mask is needed.
4. Item enter grows its height too, so the items below shift down smoothly
   (md: "the others shift down").
