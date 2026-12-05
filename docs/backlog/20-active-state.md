---
title: feat(bar): active state overlay and transition
labels: needs-alex
depends: bar-inactive, pill, hypr-appearance
---

## Goal

Pulling the bar up: blur and dim, the full bar layout, and the choreographed transition.

## Scope

- Surface `satsuma-overlay` (blur via Hyprland layer rule) + dim + bottom scrim
- Full bar layout: battery, mail pill, clock under the arc, quick-settings pill, power pill (placeholders where later issues fill in)
- Open: chevron/arc-peek click; optional `revealOnEdgeHover`. Close: empty-area click, Esc
- Transition steps and timings from bar-active.md (≤ 350 ms total)
- IPC target `satsuma` with `toggleOverlay`

## Acceptance criteria

- [ ] Matches bar-active.png layout (visual-check)
- [ ] Transition total ≤ durMax; reducedMotion makes it instant
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/bar-active.md
- satsuma-design.md §3.1

## Notes

**Needs Alex before ready:** design doc §6 Q1 (a keybind to open it?) and Q5 (`wallpaperDim` strength).
