# context-launcher.png — app launcher card

![context-launcher](context-launcher.png)

The app launcher (replaces Wofi). Opened by its own keybind (see design doc §6), on
top of whatever is on screen. Built on top of `bar-inactive.png`.

v2 (#99): [v2/context-launcher.png](v2/context-launcher.png), [v2 spec §8](v2/README.md).
Spotlight-style.

- **Card:** `Card.qml` with the launcher's look: frosted glass (`glassFill`, blurred
  behind the `satsuma-launcher` layer), 1 px `glassBorder`, radius `radiusLauncher`
  20, padding `launcherPadding` 12, shadow `shadowLauncher`; width `launcherWidth`
  640, centred, top at `launcherTop` 22 % of the screen height (240 at 1080p). No
  separator under the search field.
- **Title slot = search field** (`SearchField.qml`, 44 high, fully round, input 18).
  No title text; it has the keyboard as soon as the card opens.
- **`APPLICATIONS`** section label (`SectionLabel.qml`), `launcherLabelTop` 14 above,
  `launcherLabelLeft` 8 in, `launcherLabelBottom` 6 below. Hidden with no results.
- **Results:** up to `cardRowsVisible` result rows (`ListRow` `result`):
  `resultRowHeight` 40, radius `radiusResultRow` 10, padding 0 8, items
  `resultRowGap` 12 apart; the app chip (`AppChip.qml`, 28, radius 7, the app's
  category glyph), the name (`fontEmphasis` 14; 500 while selected) and the app's
  kind right-aligned (`fontBody` 12, `textTertiary`: the desktop entry's generic
  name, else its category). Results come from installed `.desktop` files,
  fuzzy-matched on name, then description / category.
- **Order (#151):** with an empty search, the most used apps first (launches from the
  shell: launcher, arc, keys 1–5), then by name. While typing, the best match first;
  launches only break ties. Counts: `~/.local/state/satsuma/launches.json`; without it,
  they start from Noctalia's launcher history.
- **Selected row:** the `fillControl` cursor plate (sliding `durFast`, `easeEnter`)
  and a `↵` hint at the right end. The first result is selected.
- **Footer:** a separator (`launcherFooterGap` 10 above and below), then
  `↑↓ select   ↵ open   esc close` (`fontCaption` 11, `textTertiary`, right-aligned,
  `launcherHintGap` 16 apart).
- **Keys:** typing filters, ↑/↓ move the selection, Enter launches and closes, Esc
  closes.
- No dim behind it.
