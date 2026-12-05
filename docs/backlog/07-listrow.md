---
title: feat(components): ListRow and ProfileTile
labels: ready
depends: theme
---

## Goal

Rows for networks/devices/outputs/actions/results, and the three-way profile tile.

## Scope

- ListRow: 64 tall, icon + label + optional status text + optional trailing item; selected/focus outline with `radiusCard`; hover outline at 50%
- ProfileTile: 88 tall, icon over label, selected outline; used in a 3-column grid
- Keyboard focus support (↑/↓ moves selection in a list)

## Acceptance criteria

- [ ] Matches components-extended.png and the rows in cards.png
- [ ] Selection outline animates with `durFast`
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/components-extended.md → List row, Profile tile
