# #126 — feat(theme): kitty and tmux follow the wallpaper

Issue: https://github.com/alexander-friberg/satsuma/issues/126
Branch: `feat/126-theme-kitty-tmux`

## Goal

kitty and tmux take accent and surfaces from the shared palette, live. The 16 ANSI
colours never change.

## References

- Spec: `docs/design/satsuma-theme/satsuma-theme.md` (kitty, tmux, Permissions)
- Design doc §3.8; tokens.md → Theme-sync roles
- Mockups to compare: none

## Approach

1. `theme/templates/kitty.conf`, `theme/templates/colors.tmux`, listed in
   `theme/matugen.toml`.
2. Hooks in `scripts/satsuma-theme`: `SIGUSR1` to kitty (only to processes that handle
   it), `tmux source-file`.
3. One include line each in `~/.config/kitty/kitty.conf` and `~/.tmux.conf`, with a
   `.bak`.
4. The race left from #125: hooks always run once files are written, and a locked
   `apply` no longer replaces a waiting request.

## New dependencies

None (kitty 0.51.1 and tmux 3.8a are installed).

## Edge cases to test

kitty or tmux not running; a process named kitty that doesn't handle the signal; ANSI
colours before and after; a new tmux server; the two races.

## Open questions

None.
