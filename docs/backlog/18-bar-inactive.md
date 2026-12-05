---
title: feat(bar): bar surfaces and inactive compact status
labels: ready
depends: theme, svc-hyprland, svc-battery, svc-network
---

## Goal

The always-on part of the shell: compact clock, battery and Wi-Fi, on every monitor.

## Scope

- Layer-shell surface `satsuma-bar` per monitor
- Compact status bottom-left: clock (`fontClockSmall`), small battery, Wi-Fi glyph
- Arc peek + chevron on the primary monitor only (no behavior yet)

## Acceptance criteria

- [ ] Matches bar-inactive.png positions (visual-check)
- [ ] Battery hidden without a battery
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/bar-inactive.md
- satsuma-design.md §3.1, §3.6
