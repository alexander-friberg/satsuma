---
title: feat(components): Switch
labels: ready
depends: theme
---

## Goal

The circular on/off/neutral switch, bar and compact sizes.

## Scope

- ON (green + ring), OFF (red + ring), neutral (light, no ring)
- Bar 76 and compact 44 sizes
- Toggle animation: inner disc 1 → 0.8 → 1 with color crossfade, `durFast`

## Acceptance criteria

- [ ] Matches components.png (visual-check)
- [ ] Outline never changes on toggle
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/components.md → Switch
