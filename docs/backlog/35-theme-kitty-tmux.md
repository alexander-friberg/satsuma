---
title: feat(theme): kitty and tmux follow the wallpaper
labels: ready
depends: theme-core
---

## Goal

kitty and tmux take accent and surfaces from the shared palette, live. The 16 ANSI colours never change.

## Scope

- kitty template: background, foreground, cursor, selection, tab bar, borders; ANSI 0–15 as literals from the current theme (nord)
- `include` line in `~/.config/kitty/kitty.conf`, after `kitty-themes/nord.conf`
- tmux template: status bar, window status, pane borders, message and mode styles; sourced from `~/.tmux.conf`
- Hooks: kitty reload (`SIGUSR1`, verify on 0.51.1); tmux `source-file` only when a server runs

## Acceptance criteria

- [ ] All running kitty windows and tmux change within ~2 s
- [ ] ANSI colours are identical before and after
- [ ] With kitty or tmux not running, the change succeeds and logs `skipped`
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/satsuma-theme/satsuma-theme.md

## Notes

- tmux's current theme uses ANSI names (blue, black); replace those styles after the `--- Theme ---` block.
- kitty runs at `background_opacity` 0.8; leave it.
- Show each diff and make a `.bak` before editing Alex's files.
