# #119 — feat(notifications): notification popups

Issue: https://github.com/alexander-friberg/satsuma/issues/119
Branch: `feat/119-notification-popups`

## Goal

New notifications pop up top-right as single glass notification tiles for 5 s, up to 3
stacked; click opens the notification card, × dismisses (Alex's three choices).

## References

- Design doc sections: §1 principles, §3.3 (notifications), §3.4 (the "every popup is a
  Card" rule gets the popup exception, Alex), §3.6 (primary monitor), §4.3
- Mockup files: none; `docs/design/notification-popup.md` (new) from v2 parts:
  v2/README.md §6 notification tile, components-extended.md
- Tokens used: `glassFill`, `glassBorder`, `strokeDivider`, `radiusCard`, `cardWidth`,
  `marginX`, `reservedTop`, `notificationTileGap`, `notificationSlide`, the tile's own
  tokens, `durNormal` / `durFast`. No new tokens. Config: `notificationPopupTimeout`
  5000, `notificationPopupMax` 3 (behaviour settings, next to `notificationLimit`).
- Mockups to compare: none; region capture of the top-right corner.

## Approach

1. `services/Notifications.qml`: `arrived(id)` / `removed(id)` signals, a `critical`
   role (urgency), `find(id)`, `lineOf()` moved here from NotificationCard (shared).
   `clearAll` removes the leftover rows through `remove` so `removed` fires.
2. `components/NotificationItem.qml`: `glass` (glassFill, hairline, radiusCard) and
   `closeClicked` (the × as opposed to a timeout).
3. `modules/NotificationPopups.qml` (new): one `satsuma-popup` layer per screen,
   tiles only on the primary one. A ListModel of `{ id, glyph, appName, line, time,
   critical, leaving }`, the text copied at arrival; a timer per tile (paused by
   hover, off for critical); removal from the center or overflow collapses the tile.
   Quiet while the active state or the lock is up, which clears the stack.
4. `modules/ActiveBar.qml`: `anchorOf` knows `notifications` (mail) and `battery`, so
   `ShellState.toggleCard("notifications")` places the card (and `toggleCard battery`
   works by key too).
5. `shell.qml`; `config/Config.qml`; `hypr/satsuma.lua` glass rule + `popup`.
6. Docs: notification-popup.md, design doc §3.3 / §3.4 / §5, the two skills.

## New dependencies

None.

## Edge cases to test

- Flood (DoD §2.5: 20+ in a few seconds): never more than 3 tiles; older ones only in
  the center.
- Timeout; hover pauses; critical stays.
- × removes it from the center; "Clear all" / dismiss in the card removes its popup.
- Active state opens: stack cleared, nothing new pops up until it closes. Locked: none.
- Replacement notifications (same id): no new popup.
- reducedMotion: Theme durations become 0.

## Open questions

None. Alex chose position, look and behaviour. Agent decisions are in the devlog.
