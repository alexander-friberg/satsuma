# Notification popup

No mockup: designed from v2 parts (Alex chose position, look and behaviour, #119).
Built in `shell/modules/NotificationPopups.qml` with `shell/components/NotificationItem.qml`
(`glass: true`).

## Behavior

- Every new notification pops up (replacements, e.g. a track change, update the
  center only). It also goes to the notification center as before.
- Each popup stays `Config.notificationPopupTimeout` (5 s). Hovering it pauses the
  timer (it starts again on leave). Critical urgency stays until dismissed.
- At most `Config.notificationPopupMax` (3) stack, newest on top. A newer one pushes the
  oldest off the stack (it collapses away); it stays in the center.
- **Click:** opens the active state with the notification card on the mail pill.
  **×** (on hover, as in the card): dismisses it from the center too.
- Nothing pops up while the active state (or a card) is up or while locked. Opening the
  active state clears the stack, since the card shows them all.
- Primary monitor only (design doc §3.6). No keyboard focus.

## Layout

| Element | Spec |
|---|---|
| Surface | Layer `satsuma-popup` (Top), anchored top-right, ignores exclusive zones; Hyprland blurs behind it (the glass layer rule) |
| Position | Right edge `marginX` 32 from the screen; the stack's top at `reservedTop` (just under the dots' strip) |
| Popup | The v2 notification tile (components-extended.md, v2/README.md §6) as its own glass surface: `cardWidth` 320 wide, `glassFill`, a 1 px `glassBorder` hairline, `radiusCard` 16. No title row, no divider, no shadow (the tile is clipped while it grows and collapses) |
| Stack | `notificationTileGap` 6 apart, newest on top |
| Motion | In: the tile grows and slides down from `notificationSlide` (`durNormal`, easeEnter). Out: collapses (`durFast`, easeExit); the ones below move up |
