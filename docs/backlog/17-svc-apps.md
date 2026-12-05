---
title: feat(services): desktop applications list
labels: ready
depends: scaffold
---

## Goal

Installed apps for the launcher.

## Scope

- Read desktop entries: name, description/category, icon hint, exec
- Fuzzy match: name first, then description/category
- Launch an app detached from the shell

## Acceptance criteria

- [ ] Typing a few letters gives sensible top results for common apps
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/context-launcher.md
