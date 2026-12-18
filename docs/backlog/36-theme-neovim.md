---
title: feat(theme): Neovim accent follows the wallpaper
labels: ready
depends: theme-core
---

## Goal

Accent-related highlights in Neovim follow the palette, live. Syntax colours stay.

## Scope

- Template: a Lua file for StatusLine, CursorLine/CursorLineNr, Visual, FloatBorder, WinSeparator, Search and matching plugin groups
- Loader in Alex's config: after the colorscheme, and again on `ColorScheme`
- Live reload through the `Signal` autocmd for `SIGUSR1`; verify on 0.13.0, else it applies on next start

## Acceptance criteria

- [ ] Running Neovim instances change without a restart (or the fallback is in the devlog)
- [ ] Switching colorscheme keeps the accent
- [ ] Syntax colours are unchanged
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/satsuma-theme/satsuma-theme.md

## Notes

- The colorscheme is nord with a transparent background (`lua/custom/plugins/colorscheme.lua`); keep backgrounds transparent where they are now.
- `lua/matugen.lua` is a Noctalia leftover, already commented out in `init.lua`; don't reuse its name.
- SIGUSR1 ends a process that doesn't handle it: only signal instances known to have the handler.
