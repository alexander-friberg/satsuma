# #17 — feat(services): desktop apps for the launcher

Issue: https://github.com/alexander-friberg/satsuma/issues/17
Branch: `feat/17-desktop-apps`

## Goal

`shell/services/Apps.qml`: a data-only singleton listing installed apps from
`.desktop` files (name, category, glyph, icon), fuzzy search (name first, then
keywords / category, then description), and a detached launch.

## References

- Design doc sections: §3.7 (the launcher replaces Wofi), §4.3.3
- Mockup files: `context-launcher.md` (result rows: app glyph, name, category in
  `textMuted`; fuzzy-matched on name, then description / category)
- Tokens used: none (data only)
- Mockups to compare (for `visual-check`): none (the launcher card is #31)

## API checked against the installed Quickshell 0.3.2

`quickshell-core.qmltypes`: `DesktopEntries.applications` (ObjectModel), `byId(id)`;
`DesktopEntry` `id`, `name`, `genericName`, `noDisplay`, `comment`, `icon`,
`categories`, `keywords`, `execute()` (runs detached).

## Approach

1. `shell/services/Apps.qml`: `apps` (visible entries, by name: `{ id, name,
   category, glyph, icon, keywords, description }`); `category` and `glyph` from
   the first freedesktop main category found (e.g. WebBrowser → "Internet" / `globe`,
   TerminalEmulator → "Terminal" / `terminal`; none → genericName or "Application",
   `square`); `search(query, list?)` (best first, ties by name; empty query → all);
   `launch(id)` → `execute()`.
2. Scoring (`score`): name starts with the query > a word in the name starts with
   it > name contains it > the letters in order inside the name (closer and earlier
   is better; dropped when more letters are skipped than matched) > a keyword /
   category starts with it > contains it > description contains it.
3. Tests (scratchpad): real queries against Alex's apps; fake list; launch of a
   throwaway `.desktop` (`sleep`, no window) through a test `XDG_DATA_DIRS`, alive
   after the test shell quit.

## New dependencies

None.

## Edge cases to test

- No match → empty. Empty query → all apps.
- Hidden (`NoDisplay`) entries left out.
- Unknown id → `launch` returns false.
- Apps load asynchronously on first access: the launcher must touch `Apps` at
  shell start, not only when it opens.

## Open questions

None blocking. Agent decisions (Alex's standing instruction, 2026-12-16):
1. The row glyph is a Lucide icon per main category (only what's in
   assets/icons; `square` for the rest). The entry's own icon name is kept as `icon`
   in case #31 wants it.
2. Category labels: freedesktop main categories, shortened ("Internet",
   "Utilities", …).
3. Scoring as above; the card limits the rows (4–6).
4. Terminal apps (`Terminal=true`) are launched however Quickshell's `execute()`
   handles them; not tested.
