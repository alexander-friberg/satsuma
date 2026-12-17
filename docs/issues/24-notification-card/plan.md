# #24 — feat(cards): notification card and mail badge

Issue: https://github.com/alexander-friberg/satsuma/issues/24
Branch: `feat/24-notification-card`

## Goal

The notification center: the mail pill shows the unread badge and opens the
notification card; the card lists items newest first, scrolls after ~5, dismisses by
hover x, has "Clear all", and shows "All caught up" when empty.

## References

- Design doc §3.3 (Notifications), §3.4; cards.md → Cards (Notifications, empty);
  components-extended.md → Badge, Notification item; bar-active.md (mail pill)
- Services: `Notifications` (#16: `list` newest first, `unread`, `dismiss`,
  `clearAll`, `ageOf`); card host and placement (#23)
- Tokens used: `cardWidth`, `cardPadding`, `notificationGap`, `textMuted`, `outline`,
  `fontLabel`, `pillCompact*` (via Pill), badge tokens (via Badge), `scrim`.
  **New** (measured in cards.png; agent decisions, Alex to confirm):
  `notificationVisible` 5, `notificationClearGap` 24, `iconEmpty` 52 (cards.md),
  `emptyStatePadding` 32, `emptyStateGap` 16.
- Mockups to compare: cards.png (Notifications, Notifications empty), bar-active.png
  (mail pill + badge)

## Approach

1. Tokens (tokens.md, Theme.qml).
2. `shell/modules/NotificationCard.qml`: a ListView over `Notifications.list` with
   `NotificationItem` delegates (age from a minute `SystemClock`; line = summary, then
   ": " body when both are set); height ≈ `notificationVisible` items, then it
   scrolls; items added while it is open play `enter()`; dismiss → collapse →
   `Notifications.dismiss`. "Clear all" compact Pill bottom-right. Empty state:
   `mail` at `iconEmpty` in `outline`, "All caught up" in `textMuted`.
3. `CardHost.qml`: the `notifications` kind gets title "Notifications" and that body.
4. `ActiveBar.qml`: mail pill click opens / closes the notification card above it;
   `Badge` with `Notifications.unread`, ring in `scrim`.

## New dependencies

None.

## Edge cases to test

- Flood: 20+ items (scrolls, stays ≈ 5 high).
- Empty ↔ items; Clear all empties it and hides the badge.
- Badge 1–9, then 9+.
- reducedMotion: item and badge animations use Theme durations.

## Open questions

None. Agent decisions above.
