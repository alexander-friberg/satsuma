---
title: feat(theme): Theme.qml singleton from tokens.md
labels: ready
depends: scaffold
---

## Goal

One singleton that exposes every token, so no component ever contains a literal value.

## Scope

- Every token in `tokens.md`: colors (incl. `#AARRGGBB` alpha forms), stroke, radii, spacing, component sizes, type, icons, motion
- Durations become 0 when `reducedMotion` (from `shell/config/`) is true; components read only the Theme values
- `overshoot` 1.2 for `Easing.OutBack`
- A short header comment pointing to tokens.md as the source of truth

## Acceptance criteria

- [ ] Every row in tokens.md has a matching Theme property (list any intentionally skipped in the devlog)
- [ ] Toggling `reducedMotion` changes all durations to 0
- [ ] qmllint clean
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/tokens.md
- satsuma-design.md §1.5, §4.3.1
- skill: quickshell-qml §2–3
