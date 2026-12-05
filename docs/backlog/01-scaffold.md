---
title: chore: project scaffold for the Quickshell shell
labels: ready
depends: 
---

## Goal

Create the empty structure every other issue builds on, and pin versions.

## Scope

- `shell/shell.qml` entry that starts and shows nothing yet (or a 1 px test surface)
- Folders from design doc §4.2: `shell/{theme,components,modules,services,config,assets/icons}`
- `shell/config/` with defaults: `reducedMotion: false`, `revealOnEdgeHover: false`, empty launcher app list
- Pin the installed Quickshell and Hyprland versions in `docs/dependencies.md`
- qmllint setup so `qmllint` resolves Quickshell imports (document the command in the devlog)
- Bundle the Lucide SVGs listed in `tokens.md` into `shell/assets/icons/` (record the Lucide release)

## Acceptance criteria

- [ ] `qs -p shell/` starts without errors
- [ ] `qmllint` runs clean on `shell.qml`
- [ ] Versions recorded in dependencies.md
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- satsuma-design.md §4.1, §4.2, §4.3
- docs/design/tokens.md (icon list)
