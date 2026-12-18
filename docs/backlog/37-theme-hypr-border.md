---
title: feat(theme): Hyprland active border follows the wallpaper
labels: ready
depends: theme-core
---

## Goal

The active window border is `primary`; the inactive border is `#909090`.

## Scope

- Generated Lua module, loaded by `hypr/satsuma.lua`, with a safe default when it is missing
- Apply at runtime without a full reload if the 0.57.2 API allows it; document which way works
- Check `hyprctl configerrors` after applying and revert on error
- Design doc rule 1.2, tokens.md and the hyprland-lua skill

## Acceptance criteria

- [ ] The active border changes within ~2 s of a wallpaper change
- [ ] The inactive border stays `#909090`
- [ ] No config errors; with no generated file Hyprland still loads cleanly
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/satsuma-theme/satsuma-theme.md
- skill: hyprland-lua

## Notes

- This replaces the white `.14` hairline on both borders from #100 (the spec's decision table).
- `hyprctl` doesn't work from the agent's sandbox: Alex runs the live check.
