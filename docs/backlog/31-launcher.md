---
title: feat(launcher): app launcher card (replaces Wofi)
labels: needs-alex
depends: card, smallparts, listrow, svc-apps
---

## Goal

The keyboard-first app launcher.

## Scope

- Surface `satsuma-launcher`, centered on the focused monitor
- Search field in the title slot, focused on open
- Results as ListRows, first selected; ↑/↓, Enter, Esc
- IPC `satsuma toggleLauncher`; the keybind goes in `hypr/` binds

## Acceptance criteria

- [ ] Matches context-launcher.png
- [ ] Opens and is usable within one frame of the keypress (no visible delay)
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/context-launcher.md
- skill: hyprland-lua §4

## Notes

**Needs Alex before ready:** design doc §6 Q2 (which keybind opens the launcher).
