---
title: feat(components): Card
labels: ready
depends: pill
---

## Goal

The card container every popup uses.

## Scope

- Outline, fill `surface`, `radiusCard`, `cardWidth`, padding, title + 1 px divider + body slot
- Title row variants: close `x` (default), a trailing Switch (toggle cards), or a full-width slot (launcher search)
- Optional title-row controls: window controls, hamburger
- Open/close animation (scale 0.92 → 1 + fade from an origin point; reverse with `easeExit`)

## Acceptance criteria

- [ ] Matches the cards in cards.png structurally (visual-check with a dummy body)
- [ ] Animation origin can be set by the opener
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/components.md → Card
- docs/design/cards.md → Title row
