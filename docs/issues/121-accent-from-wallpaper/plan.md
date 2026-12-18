# #121 — feat(theme): accent from the wallpaper (waypaper + matugen)

Issue: https://github.com/alexander-friberg/satsuma/issues/121
Branch: `feat/121-accent-from-wallpaper`

## Goal

Picking a wallpaper in waypaper sets the shell's `accent` from it, live; a colour of
Alex's own can be set instead. Only `accent` follows (Alex); everything else stays
v2's fixed white/black opacities.

## References

- Design doc sections: §1.2 coloring (the one colour), §3.7 (wallpaper picker),
  §4.2 layout, §4.3 rules 1 and 3 (Theme reads only Config)
- Mockup files: none; `docs/design/lock-screen.md` (its wallpaper)
- Tokens used: `accent` (#6d9863 stays the default)
- Mockups to compare: none. Live check that a toggle and a chip follow the accent.

## Approach

1. `matugen/theme.json.tmpl`: `{ accent: palettes.primary tone 60, wallpaper: image }`.
   Tone 60 because `#6d9863` sits at L* 58.6: same lightness, white keeps its contrast
   (3.17 vs 3.32 on mountain-side). Template syntax `{{palettes.primary._60.hex}}`
   (checked on matugen 4.2: numeric keys need the `_` prefix).
2. `scripts/set-wallpaper.sh <image> | --accent '#rrggbb'`: matugen with a generated
   config (dark, `--prefer saturation`, `--fallback-color #6d9863`) into a temp file,
   validated with jq, then an atomic rename to `~/.cache/satsuma/theme.json`; then
   `qs ipc call satsuma reloadTheme`. A file matugen can't read (videos) leaves the
   theme as it was. `--accent` writes the hex exactly and keeps the wallpaper.
3. `config/Config.qml`: a FileView on theme.json (watched, plus `reloadTheme()`),
   validated: `Config.accent` ("" = default), `Config.wallpaper` = picked, else
   `defaultWallpaper`.
4. `theme/Theme.qml`: `accent` = `Config.accent` or `#6d9863`. Theme still reads
   only Config (§4.3.3).
5. `shell.qml`: IPC `reloadTheme`.
6. Docs: design doc §1.2, §3.7, §4.2; tokens.md; lock-screen.md; dependencies.md.
7. waypaper's `post_command` lives in Alex's `~/.config/waypaper/config.ini`, outside
   the repo: Alex adds one line (PR).

## New dependencies

matugen 4.2.0 (extra) and waypaper 2.9 (AUR), installed by Alex; `jq` (already in use).

## Edge cases to test

- No theme.json yet / malformed / invalid colour → `#6d9863`, default wallpaper.
- The file created after the shell started → picked up through `reloadTheme`.
- Video or unreadable image → theme unchanged, script exits 0.
- Greyscale image (no usable colour) → the fallback hue (green), not matugen's blue.
- `--accent` with a bad value → refused, exit 1.
- Spaces in file names (waypaper quotes `$wallpaper`).

## Open questions

None. Alex chose accent only, waypaper, matugen. Tone 60 and the exact own colour are
agent decisions (devlog).
