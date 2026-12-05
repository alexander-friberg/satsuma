---
title: feat(services): brightness and night mode
labels: ready
depends: scaffold
---

## Goal

Screen brightness and a night mode with adjustable warmth.

## Scope

- Brightness get/set ±5%
- Night mode on/off and warmth 0–100%
- Choose the night-mode backend (e.g. hyprsunset) in the plan and record it in dependencies.md

## Acceptance criteria

- [ ] Night mode survives a shell reload in the same state
- [ ] Desktop monitors without backlight control: brightness hidden or disabled, no errors
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/cards.md → Brightness
- docs/dependencies.md

## Notes

The backend choice goes in plan.md; if it needs installing, that's a stop point for Alex.
