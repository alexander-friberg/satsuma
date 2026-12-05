---
title: feat(cards): power card
labels: ready
depends: card-host, listrow
---

## Goal

Lock, log out, suspend, reboot, shut down.

## Scope

- Five ListRows; focus starts on Lock
- Each action runs immediately on click, no confirmation
- Opened by the power pill

## Acceptance criteria

- [ ] Matches cards.png
- [ ] Test the actions by checking the command each one runs (log it) instead of actually rebooting
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/cards.md → Power
- satsuma-design.md §3.3

## Notes

Never actually trigger log out/reboot/shutdown while testing: Alex's session is live.
