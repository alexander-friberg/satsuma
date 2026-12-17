# context-volume-card.png — a card open over the active bar

![context-volume-card](context-volume-card.png)

Shows how cards sit in the active state, using the Volume card as the example. Built
on top of `bar-active.png`.

- **Position:** card bottom 24 px above the top of the bar pills (y = 938 at 1080p),
  centered on the quick-settings pill (x 1362–1766). Every card follows the same rule
  relative to whatever opened it, clamped to `marginX` from the screen edge.
- **Pressed icon:** the icon that opened the card gets a `pressedRing` (40 px, #87) ring (outline color,
  3 px, 85% opacity) inside the quick-settings pill while its card is open.
- **Unread badge:** the mail pill shows the badge (here 3) on its top-right corner.
- **One card at a time.** Opening another card closes the current one (exit animation,
  then enter).
- Open/close animation: [components.md](components.md) → Card.
