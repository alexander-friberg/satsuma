---
title: feat(hypr): appearance, animations and layer rules from tokens
labels: needs-alex
depends: 
---

## Goal

Make windows and animations match the design, and prepare layer rules for the shell.

## Scope

- `hypr/` Lua modules: border (`strokeFrame`, `outline`), rounding (`radiusFrame`), curves `satsuma_enter`/`satsuma_exit`, animation speeds from tokens
- Layer rules for `satsuma-overlay` (blur, ignore alpha) and other satsuma namespaces as needed
- Tell Alex the exact `require` line(s) to add to his own hyprland.lua; never edit it

## Acceptance criteria

- [ ] `hyprctl configerrors` clean after reload
- [ ] Window border/rounding visually match bar-inactive.png
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- satsuma-design.md §3.2, §4.5
- docs/design/tokens.md → Hyprland equivalents
- skill: hyprland-lua

## Notes

**Needs Alex before ready:** design doc §6 Q4 (does rounding 56 apply to every window, including floating/dialogs?) and Q8 (exact `gaps_out`).
