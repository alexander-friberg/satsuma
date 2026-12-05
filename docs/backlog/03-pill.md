---
title: feat(components): Pill, IconButton and Chevron
labels: ready
depends: theme
---

## Goal

The base outlined button shapes from the first component sheet.

## Scope

- `Pill.qml`: outline, sizes (bar wide/narrow, compact), content slot (text, icon, icon row), hover/press/disabled states
- Radius rule: `radiusPill` in the bar, `radiusCard` inside cards (a property set by the parent context)
- `IconButton.qml`: glyph button (menu, square, minus, x) in `outline` color, hover scale
- `Chevron.qml`: up/down via 180° rotation animation

## Acceptance criteria

- [ ] Matches components.png / components.md (visual-check)
- [ ] All values from Theme
- [ ] Hover/press animations use the token curves
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/components.md
- docs/design/components-extended.md (inner radius rule)
