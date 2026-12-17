# #62 — feat(hypr): window frame at 1:1 with the mockups

Issue: https://github.com/alexander-friberg/satsuma/issues/62
Branch: `feat/62-hypr-one-to-one`

## Goal

Hyprland's border, rounding and gaps match the mockups physically, like the shell
since #20 (design doc §1.5). Alex chose this in chat on 2026-12-17.

## References

- Design doc §1.5, §4.5; tokens.md → Hyprland equivalents
- Stubs `/usr/share/hypr/stubs/hl.meta.lua`: `hl.get_monitors()` → `HL.Monitor`
  with `focused`, `scale`
- Tokens used: `strokeFrame`, `radiusFrame`, `gapsOut` (values unchanged)
- Mockups to compare: bar-inactive.png (frame)

## Approach

1. `hypr/satsuma.lua`: `monitorScale()` (focused monitor, else the first, else 1) and
   `px(v)` = v / scale rounded; border, rounding and gaps go through `px()`.
2. tokens.md (Hyprland equivalents) and design doc §4.5: say so.

## New dependencies

None.

## Edge cases to test

- `luac -p`; dry run with stubbed `hl.*` at scale 1.6 → 4 / 10 / 35.
- Live reload: `configerrors` empty, `getoption` 4, 10, 35.
- Scale 1 → unchanged values (6 / 16 / 56) (dry run).
- Limits: mixed scales (#32); a runtime scale change needs a reload.

## Open questions

None.
