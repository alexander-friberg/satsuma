---
title: feat(services): Hyprland workspaces and monitors
labels: ready
depends: scaffold
---

## Goal

Data the bar needs about workspaces and monitors.

## Scope

- Per monitor: occupied workspaces + active one, sorted
- Primary monitor detection
- Switch / next / previous workspace actions
- Updates live on workspace and monitor changes

## Acceptance criteria

- [ ] Adding/removing windows and monitors updates the data without reload
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- satsuma-design.md §3.3, §3.6
- skill: quickshell-qml §4
