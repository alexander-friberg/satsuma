# #9 — feat(hypr): appearance, animations and layer rules from tokens

Issue: https://github.com/alexander-friberg/satsuma/issues/9
Branch: `feat/9-hypr-appearance`

## Goal

Windows get the mockup's frame (border `strokeFrame` in `outline`, rounding
`radiusFrame`, `gapsOut` around windows; the bar reserves its own space, #59), Hyprland animations use the Satsuma curves
and durations, and the shell's layers get their rules. All in one repo module that
Alex loads with one line in `~/.config/hypr/hyprland.lua`.

## References

- Design doc sections: §1, §3.2 (window frame), §4.3, §4.4, §4.5, §6 Q4 + Q8
  (answered by Alex on #9: "Ok" to both proposals)
- Mockup files: `docs/design/bar-inactive.md`
- Hyprland 0.57.2: wiki source at the 0.57.2 release (hyprland-wiki `32b4f02`):
  `configuring/_index.md` (require), `core/animations.md`, `core/rules/layer-rules.md`,
  `core/config-options.md`; stubs `/usr/share/hypr/stubs/hl.meta.lua`
  (`gaps_out: integer|{top,right,bottom,left}`, colors `string|HL.Gradient`)
- Tokens used: `strokeFrame`, `outline`, `radiusFrame`, `easeEnter` / `easeExit`
  (beziers), `durFast` / `durNormal`, `scaleCardOpen`; **new:** `gapsOut` 16
  (Alex, #9; replaced the first answer 88 / 24, see devlog)
- Mockups to compare: `bar-inactive.png` (window frame and clearance)

## Approach

1. Tokens (first commit): add the gaps token to tokens.md and Theme.qml,
   the `scaleCardOpen` → `popin 92%` row in the Hyprland equivalents, design doc §4.5
   rows, mark §6 Q4 and Q8 decided.
2. `hypr/satsuma.lua`, one file (a `require` inside a required file resolves against
   `hyprland.lua`'s folder, not the repo, so splitting it needs absolute paths):
   - a local `T` table mirroring the tokens it uses (as Theme.qml does), with the
     Hyprland conversions (`rgba(909090ff)`, deciseconds);
   - `hl.config`: `general.border_size`, `general.col.active_border` /
     `inactive_border`, `general.gaps_out` (`gapsOut`), `decoration.rounding`;
   - `hl.curve("satsuma_enter" / "satsuma_exit", { type = "bezier", … })`;
   - `hl.animation` for every leaf Alex's config sets explicitly that is about
     windows, fades, borders and workspaces (a set child doesn't inherit from its
     parent, so each one is set): `windows`, `windowsIn`, `windowsOut` (`popin 92%`),
     `fade`, `fadeIn`, `fadeOut`, `border`, `workspaces`, `workspacesIn`,
     `workspacesOut`. Mapping (agent decision, Alex to confirm): appearing / moving
     into place → `satsuma_enter` `durNormal`; closing, fades, border colour →
     `satsuma_exit` `durFast`; workspaces keep Alex's `fade` style, `satsuma_exit`
     `durNormal`. Layers, special workspaces and zoom are left as they are.
   - `hl.layer_rule`: `satsuma-overlay` → `blur = true`, `ignore_alpha` (§4.5);
     all `^satsuma-` layers → `no_anim = true`, because the shell animates its own
     surfaces and Alex's global `layersOut` is linear (rule 1.3).
3. `luac -p hypr/satsuma.lua` for syntax. Then **stop (S5):** give Alex the exact line
   for the end of `hyprland.lua` (after `noctalia.apply_theme()`, which otherwise
   overrides the border colours):
   `pcall(require, "/home/alex/projects/satsuma/hypr/satsuma")`. Alex adds it and
   reloads (`hyprctl reload` asks Alex anyway).
4. After the reload: `hyprctl configerrors`; `hyprctl getoption` for border_size,
   rounding, gaps_out, col.active_border; screenshot vs `bar-inactive.png`.

## New dependencies

None.

## Edge cases to test

- `configerrors` empty after reload; a missing repo path doesn't break Alex's config
  (the `pcall`).
- Floating window and a small dialog: rounding 56 still looks right (§6 Q4 note).
- Fullscreen window: no gaps, no border (Hyprland default behaviour, unchanged).
- Two windows tiled: `gaps_in` stays Alex's (7; not a token).
- Alex's "lone tiled window: no border" rules (`w[tv1]`, `f[1]`) hide the frame on a
  single window, which the mockup shows framed. Not changed (Alex's config); flagged.
- Monitor scale 1.6: gaps are logical px, same as the shell's tokens.
- Keeping windows clear of the Satsuma bar is the bar's exclusive zone: #59.

## Open questions

None blocking. Agent decisions to confirm in the PR: the animation mapping,
`popin 92%`, `no_anim` on satsuma layers, leaving `rounding_power` (Alex has 6, a
squircle; not a token).
