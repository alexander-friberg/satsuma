# #128 — feat(theme): Hyprland active border follows the wallpaper

Issue: https://github.com/alexander-friberg/satsuma/issues/128
Branch: `feat/128-theme-hypr-border`

## Goal

The active window border is the palette's `primary`; the inactive one is `#909090`.

## References

- Spec: `docs/design/satsuma-theme/satsuma-theme.md` (Hyprland window border)
- Design doc §1.2, §3.2, §3.8, §4.5; skill `hyprland-lua`
- Tokens used: `accent`, new `frameInactive` (from the spec)
- Mockups to compare: none

## Approach

1. `theme/templates/hypr.lua`, listed in `theme/matugen.toml`.
2. `hypr/satsuma.lua` reads it on every config load, with `#6d9863` when it is missing
   or malformed.
3. `hook_hypr`: `hyprctl eval` sets only the active border, without a reload.
4. Docs and the `hyprland-lua` skill.

## New dependencies

None.

## Edge cases to test

Missing, broken or malformed generated file; a colour Hyprland refuses; no Hyprland.

## Open questions

None.
