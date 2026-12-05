---
title: feat(services): battery and power profiles
labels: ready
depends: scaffold
---

## Goal

Battery state, health and power profile, with a clean "no battery" case.

## Scope

- Present/absent, percent, charging, time to empty/full
- Health: full ÷ design capacity, capacities in Wh, charge cycles (optional: absent → hidden)
- Power profiles: list, current, set (power-profiles-daemon)
- Low state below 15%

## Acceptance criteria

- [ ] On a machine without a battery: `present` is false and nothing errors
- [ ] Profile switch reflects in the service immediately
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/cards.md → Battery card
- docs/dependencies.md (power-profiles-daemon)

## Notes

Installing power-profiles-daemon is Alex's job (stop point S4) if it is missing.
