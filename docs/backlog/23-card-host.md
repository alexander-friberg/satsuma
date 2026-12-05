---
title: feat(cards): card placement and pressed state
labels: ready
depends: card, active-state
---

## Goal

Shared logic for opening cards from bar elements.

## Scope

- Surface `satsuma-card`; card bottom `cardOffset` above the pills, centered on the opener, clamped to `marginX`
- Only one card open at a time (close then open)
- Pressed ring on the quick-settings icon while its card is open
- Close on outside click / Esc

## Acceptance criteria

- [ ] Matches context-volume-card.png placement with a dummy card (visual-check)
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/context-volume-card.md
- docs/design/cards.md → Placement
