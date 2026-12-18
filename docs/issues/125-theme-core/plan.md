# #125 — feat(theme): theme-sync core, the satsuma-theme CLI and one shared palette

Issue: https://github.com/alexander-friberg/satsuma/issues/125
Branch: `feat/125-theme-core`

## Goal

One matugen palette per wallpaper, shared by every target, driven by one CLI. The
shell is the first target; #126–#131 add the rest.

## How it was wired before (#121)

waypaper `post_command` → `scripts/set-wallpaper.sh` → matugen with
`matugen/theme.json.tmpl` (tone 60 of the primary palette) →
`~/.cache/satsuma/theme.json` → `Config.accent` (FileView + IPC `reloadTheme`) →
`Theme.accent`. This issue replaces the script and the file; the shell side stays.

## References

- Spec: `docs/design/satsuma-theme/satsuma-theme.md`
- Design doc sections: §1.2, §3.7, new §3.8, §4.2, §4.3.3
- Tokens used: `accent` (now `primary`), new `textOnAccent` (`on_primary`, from the
  spec's role table), `toggleKnobColor`, `durFast`, `easeExit`
- Mockups to compare: none; the spec's colours replace the mockup's white knob

## Approach

1. Issues #125–#131 from the spec, through `docs/backlog/34`–`40`.
2. `theme/matugen.toml` + `theme/templates/palette.json`.
3. `scripts/satsuma-theme` (Python, standard library): source colour → dull check →
   contrast check → render into staging → move into `~/.cache/satsuma/theme/` → hooks.
4. Shell: Config reads `palette.json`; Theme gets `textOnAccent`; Toggle and IconChip
   use it on `accent`.
5. `hypr/satsuma.lua`: `reapply` at login. waypaper's `post_command` → `apply`.
   `~/.local/bin/satsuma-theme` links to the script.
6. Remove `scripts/set-wallpaper.sh` and `matugen/`. Docs.

## New dependencies

python (already installed; waypaper needs it too), standard library only.

## Edge cases to test

Spec's acceptance criteria for the core, plus: video or missing file, odd file names,
nothing cached yet, a hook that hangs, fails or whose program is missing.

## Open questions

None.
