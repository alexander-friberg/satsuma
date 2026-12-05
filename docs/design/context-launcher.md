# context-launcher.png — app launcher card

![context-launcher](context-launcher.png)

The app launcher (replaces Wofi). Opened by its own keybind (see design doc §6), on
top of whatever is on screen. Built on top of `bar-inactive.png`.

- **Card:** `surface`, `outline` 5, `radiusCard`, width 640, centered horizontally,
  top at about 24% of the screen height (260 at 1080p).
- **Title slot = search field.** No title text. The field is a full pill (the one
  exception to the inner radius rule) and has focus as soon as the card opens.
- **Results:** up to 4–6 list rows (`rowHeight` 64): app glyph, app name (20 px),
  category in `textMuted`. The first result is selected (outline, `radiusCard`).
  Results come from installed `.desktop` files, fuzzy-matched on name, then
  description/category.
- **Footer hint:** `↑↓ select · Enter launch · Esc close` in `textMuted` 14,
  right-aligned.
- **Keys:** typing filters, ↑/↓ move the selection (the outline moves with `durFast`,
  `easeEnter`), Enter launches and closes, Esc closes.
- No blur or dim behind it.
