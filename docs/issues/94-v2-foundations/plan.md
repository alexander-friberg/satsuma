# #94 — feat(design): v2 foundations: glass tokens, type weights, blur

Issue: https://github.com/alexander-friberg/satsuma/issues/94
Branch: `feat/94-v2-foundations`

## Goal

The base every v2 issue builds on: v2's colour, fill, text, shadow and type tokens,
the design doc's principles rewritten for v2, and Hyprland blurring behind glass.
No layout changes.

## References

- docs/design/v2/README.md §1, §2, §9 (#93); Alex's answers on #96 / #100 / #101
  and his confirmation of the spec's agent decisions; #93 review note (image size).
- satsuma-design.md §1; tokens.md; hypr/satsuma.lua layer rules (#20, #83).
- Tokens added: `glassFill`, `glassFillBar`, `glassBorder`, `glassBorderBar`,
  `separator`, `fillTile`, `fillHover`, `fillControl`, `fillSelected`,
  `fillPressed`, `textPrimary`, `textSecondary`, `textTertiary`, `accent`, `onFill`,
  `shadowCard`, `shadowLauncher`, `shadowText`, `fontCaption`, `fontBody`,
  `fontRow`, `fontEmphasis`, `fontInput`, `fontWeightLight`, `fontWeightMedium`,
  `fontWeightSemiBold`, `gridCard`, `durClose`.
- Mockups: none to compare (nothing visible changes).

## Approach

1. tokens.md: v2 sections (colour, type), `gridCard`, `durClose`; the v1 outline
   section marked as v1. Theme.qml mirrors them (`#AARRGGBB`; shadows split into
   y, blur and colour).
2. satsuma-design.md §1.1–1.4 rewritten for v2, with a migration note (v1 parts
   keep their look until their issue); §1.5 notes the 4 px card grid.
3. hypr/satsuma.lua: `satsuma-glass` layer rule (bar, card, launcher): no_anim,
   blur, ignore_alpha 0.42; the no-anim rule keeps only the dots (one rule per
   layer, #20).
4. v2 spec: Alex's answers (Q1 keep the `x`; Q2–Q4 ok), the agent decisions
   marked confirmed, the image-size note.

## New dependencies

None (the font weights are installed).

## Edge cases to test

- Hyprland reloads without errors; the v1 shell looks unchanged (its surfaces are
  opaque or fully transparent, so the new blur has nothing to show yet).
- lint clean; the shell reloads without new warnings.

## Open questions

None.
