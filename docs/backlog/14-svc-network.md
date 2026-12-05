---
title: feat(services): Wi-Fi state and networks
labels: ready
depends: scaffold
---

## Goal

Wi-Fi radio, connection and nearby networks.

## Scope

- Radio on/off
- Current network, signal strength
- Scan list: name, strength, secured, saved
- Connect to saved network; secured unsaved → open a password prompt is out of scope (note it)

## Acceptance criteria

- [ ] No Wi-Fi hardware: service reports unavailable, no errors
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/cards.md → Wi-Fi
