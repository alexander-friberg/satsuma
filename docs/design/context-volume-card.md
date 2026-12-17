# context-volume-card.png — a card open over the active bar

![context-volume-card](context-volume-card.png)

Shows how cards sit in the active state, using the Volume card as the example. Built
on top of `bar-active.png`.

- **v2 (#98):** see [v2/context-volume-card.png](v2/context-volume-card.png) and the
  v2 spec §7.
- **Position:** card bottom `cardOffset` 12 above the top of the bar pills, centred on
  what opened it (a quick-settings card on its segment), clamped to `marginX` 32 from
  the screen edge: the sound card is clamped, its right edge flush with the power
  pill's.
- **Pressed segment:** the segment that opened the card shows `fillPressed` while its
  card is open (v1's pressed ring is gone).
- **Unread count:** the mail pill shows the count as text next to its icon (no badge).
- **One card at a time.** Opening another card closes the current one (exit animation,
  then enter).
- Open/close animation: [components.md](components.md) → Card.
