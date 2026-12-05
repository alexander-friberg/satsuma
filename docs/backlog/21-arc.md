---
title: feat(bar): arc launcher
labels: needs-alex
depends: active-state
---

## Goal

The five-app arc above the clock.

## Scope

- Arc geometry from tokens; five slots at equal angles
- Apps from `shell/config/` launcher list
- Hover lift + scale; click launches and closes the overlay
- Staggered rise on open

## Acceptance criteria

- [ ] Matches bar-active.png (visual-check)
- [ ] Changing the config list changes the arc without code changes
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/bar-active.md → Arc launcher

## Notes

**Needs Alex before ready:** design doc §6 Q3 (which app in each slot, and what the "settings" slot opens).
