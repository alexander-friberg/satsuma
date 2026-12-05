---
title: feat(bar): quick-settings pill
labels: ready
depends: active-state, svc-audio, svc-brightness, svc-network, svc-bluetooth
---

## Goal

The four-icon pill and its click/scroll behavior.

## Scope

- Click: Bluetooth/Wi-Fi toggle, volume mute, brightness night mode (icon swaps sun → moon)
- Scroll: volume/brightness ±5%
- Right-click: emits "open card" (cards come in later issues)
- Icon states reflect services (off, muted, night mode)

## Acceptance criteria

- [ ] Each interaction verified against the services
- [ ] Matches bar-active.png
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/bar-active.md → Interactions
- satsuma-design.md §3.3
