---
title: feat(cards): Wi-Fi card
labels: ready
depends: card-host, svc-network, listrow, switch
---

## Goal

Wi-Fi switch and network list.

## Scope

- Master switch in the title row
- Networks as ListRows: connected/saved status, lock for secured, glyph by strength
- Click to connect (saved networks)

## Acceptance criteria

- [ ] Matches cards.png
- [ ] Radio off: list hidden or empty state (describe the choice in the devlog)
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/cards.md → Wi-Fi
