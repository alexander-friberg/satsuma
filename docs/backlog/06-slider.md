---
title: feat(components): Slider and read-only meter
labels: ready
depends: theme
---

## Goal

Value slider at bar and card sizes, plus a non-interactive meter.

## Scope

- Bar (76, full pill, inset 8) and compact (38, radius 20, inset 5)
- Drag, click, scroll (±5%) input; `valueChanged` out
- Fill follows with `durFast`, `easeExit`
- Meter variant: same look, no input

## Acceptance criteria

- [ ] Matches components-extended.png (visual-check)
- [ ] Scroll step 5%
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/components-extended.md → Slider
