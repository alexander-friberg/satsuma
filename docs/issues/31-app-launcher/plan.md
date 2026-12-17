# #31 — feat(launcher): app launcher card (replaces Wofi)

Issue: https://github.com/alexander-friberg/satsuma/issues/31
Branch: `feat/31-app-launcher`

## Goal

The keyboard-first app launcher: a `satsuma-launcher` surface on the focused monitor,
the search field in the title slot (focused on open), results as list rows (first
selected), ↑/↓, Enter, Esc; IPC `satsuma toggleLauncher`; the keybind in `hypr/`.

## References

- Design doc §3.5, §4.4, §6 Q2 (decided by Alex on #31: `SUPER + Space`);
  context-launcher.md; components-extended.md → Search field, List row
- Services: `Apps` (#17: `search`, `launch`); SearchField (#17), RowList (#7), Card
  (#5); skill `hyprland-lua` §4
- Tokens used: `launcherWidth`, `cardRowsVisible` (#27), `cardItemGap` (#25),
  `fontTiny`, `textMuted`, card / row / search-field tokens (via components).
  **New:** `launcherTop` 0.24 (context-launcher.md "about 24%"), `launcherHintGap` 32
  (measured ≈ 33; agent decision).
- Mockups to compare: context-launcher.png

## Approach

1. Tokens; design doc §6 Q2 decided.
2. `ShellState`: `launcherOpen`, `launcherScreen`, `toggleLauncher(screenName)`,
   `closeLauncher()`. The IPC handler passes `Workspaces.focusedName` (new) because a
   service can't read a singleton from its own folder under qmllint (#20).
3. `shell/modules/Launcher.qml`: full-screen transparent `satsuma-launcher` layer
   (Overlay, keyboard Exclusive while open) on that monitor; a click outside closes.
   A Card (`launcherWidth`, top at `launcherTop`, grows from its top centre) with a
   SearchField as `titleItem` and no title control; a RowList of the best
   `cardRowsVisible` results (`Apps.search`; glyph, name, category), the first
   selected; the field's ↑/↓ / Enter / Esc drive the list; launching closes the
   launcher. Footer: the three key hints, right-aligned.
4. `shell.qml`: `Launcher {}` and IPC `toggleLauncher`.
5. `hypr/satsuma.lua`: `SUPER + SPACE` → `qs … ipc call satsuma toggleLauncher`,
   behind `shellBinds = false` until #32 (today Noctalia's launcher owns the key and
   the shell doesn't run at login). The layer is already in `satsuma-no-anim`.

## New dependencies

None.

## Edge cases to test

- Open / close through IPC; the layer maps and unmaps.
- Empty query: the first apps by name; no match: no rows.
- Opens on the focused monitor; focus moves while open: it stays.
- reducedMotion: Card's animations are zeroed.

## Open questions

None. Agent decisions: the bind is off until #32; empty query shows the first apps by
name; no-match shows no rows.
