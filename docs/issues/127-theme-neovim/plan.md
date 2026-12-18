# #127 — feat(theme): Neovim accent follows the wallpaper

Issue: https://github.com/alexander-friberg/satsuma/issues/127
Branch: `feat/127-theme-neovim`

## Goal

Accent-related highlights in Neovim follow the palette, live. Syntax colours stay.

## References

- Spec: `docs/design/satsuma-theme/satsuma-theme.md` (Neovim, Permissions)
- Design doc §3.8; tokens.md → Theme-sync roles
- Mockups to compare: none

## Approach

1. `theme/templates/nvim.lua`, listed in `theme/matugen.toml`: changes only the given
   colours of each group, so what the colorscheme set besides them stays.
2. `hook_nvim`: SIGUSR1 to the Neovim processes that handle it.
3. A loader at the end of `~/.config/nvim/init.lua`: runs after the colorscheme, on
   `ColorScheme` and on `Signal SIGUSR1`.

## New dependencies

None (Neovim 0.13.0 is installed).

## Edge cases to test

No generated file yet; switching colorscheme; Neovim not running; syntax colours before
and after.

## Open questions

None.
