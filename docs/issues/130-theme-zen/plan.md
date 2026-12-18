# #130 — feat(theme): Zen Browser follows the wallpaper

Issue: https://github.com/alexander-friberg/satsuma/issues/130
Branch: `feat/130-theme-zen`

## Goal

Zen's toolbar, tabs, sidebar and popups use the palette after its next restart.

## References

- Spec: `docs/design/satsuma-theme/satsuma-theme.md` (Zen Browser, Permissions)
- Design doc §3.8; tokens.md → Theme-sync roles
- Mockups to compare: none

## Approach

1. `theme/templates/zen.css`, listed in `theme/matugen.toml`. Variable names come from
   the stylesheets in the installed package (`browser/omni.ja`, 1.23.4).
2. `hook_zen`: nothing to run; logged as "applies when Zen restarts".
3. The profile's `chrome/userChrome.css` imports the generated file.
4. From #127's review: `tint()` in `nvim.lua` drops `default` and `reverse`.

## New dependencies

None.

## Edge cases to test

Dark scheme; private windows; the pref in `user.js`; Zen running during a change.

## Open questions

None.
