---
title: feat(services): notification server (replaces Mako)
labels: ready
depends: scaffold
---

## Goal

Receive desktop notifications in the shell.

## Scope

- Notification server: app name, glyph hint, summary/body, time
- Unread count, dismiss one, clear all
- Handle floods (20+ in a few seconds) without UI stalls

## Acceptance criteria

- [ ] `notify-send` shows up in the service
- [ ] Works while Mako is stopped; document how to stop Mako for testing
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- satsuma-design.md §3.3, §3.7

## Notes

Only one notification server can run at a time: testing requires stopping Mako. Ask Alex before stopping it (stop point S5).
