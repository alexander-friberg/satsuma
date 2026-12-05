# #2 — feat(theme): Theme.qml singleton from tokens.md

Issue: https://github.com/alexander-friberg/satsuma/issues/2
Branch: `feat/2-theme-singleton`

## Goal

`shell/theme/Theme.qml`: one singleton exposing every token in `tokens.md`, with
durations that drop to 0 when `Config.reducedMotion` is true.

## References

- Design doc sections: §1.3 (motion), §1.5 (tokens), §4.3.1 (Theme is the only
  source of values), §4.3.3 (layers, proposed), §2.5 (DoD incl. singleton lint
  exception)
- Mockup files: none
- Tokens used: **all** of `tokens.md` (that is the issue)
- Mockups to compare (for `visual-check`): none (nothing visible)

## Approach

1. `shell/theme/Theme.qml`: `pragma Singleton`, root `Singleton` (as `Config.qml`),
   header comment: tokens.md is the source of truth, change it there first.
   Sections in tokens.md order, one `readonly property` per row, same name as the
   token:
   - **Color:** `color` properties; alpha tokens in Qt `#AARRGGBB` form
     (`outlineInBar: "#d9909090"`, `wallpaperDim: "#66000000"`).
     `batteryLow: switchOff` (alias binding, not a new literal).
   - **Stroke and radius:** `stroke`, `strokeFrame`, `strokeDivider`, `radiusCard`,
     `radiusFrame`. `radiusPill(height)` / `radiusSwitch(size)` are functions
     (Alex, open question 2).
   - **Spacing / component sizes:** `int` properties as in the table. Two-value rows
     split into `batteryLargeWidth`/`batteryLargeHeight` and
     `batterySmallWidth`/`batterySmallHeight`.
   - **Typography:** `fontFamily`, the `font*` sizes, `fontBadge: 16` plus
     `fontBadgeWeight: Font.Bold`, `fontWeight: Font.Normal` (Regular).
   - **Icons:** `iconStroke`, `iconLauncher`, `iconBar`, `iconCard`, `iconRow`;
     `iconSet` becomes `iconDir` (`Quickshell.shellPath("assets/icons")`: Quickshell
     runs QML from a symlinked build dir, so a path relative to Theme.qml would not
     find the icons) plus `function icon(name)` returning the SVG's path.
   - **Motion:** `durFast`, `durNormal`, `durMax`, `stagger` as
     `Config.reducedMotion ? 0 : <value>` (stagger too: tokens.md says every duration); `easeEnter: Easing.OutBack`,
     `overshoot: 1.2`, `easeExit: Easing.OutCubic`.
   - Not mirrored: the "Hyprland equivalents" table (Lua config, not QML) and the
     `reducedMotion` row itself (lives in `Config`, read by Theme). Listed in the
     devlog.
2. `shell.qml`: extend the Config debug touch to also log the Theme durations and
   `Theme.icon("wifi")`, so a broken Theme fails at startup and Quickshell generates
   the `qs.theme` qmldir for lint.
3. Verify: script that extracts every token name from tokens.md and checks a
   property with that name (or the documented split/rename) exists in Theme.qml.
   Toggle `reducedMotion` in Config, restart, confirm all durations log 0; revert.
4. Lint with `/usr/lib/qt6/bin/qmllint -I <buildDir>` (only the §2.5 singleton
   exception allowed).

## New dependencies

None.

## Edge cases to test

DoD edge cases N/A (nothing drawn). Issue-specific:
- `reducedMotion: true` → `durFast`, `durNormal`, `durMax`, `stagger` all 0.
- `stagger` goes to 0 too (tokens.md: "every duration above is treated as 0").
- Every token row present (scripted check).

## Open questions

Answered by Alex (2026-12-05): 1 yes, 2 yes. Q3 is answered by tokens.md ("every
duration above is treated as 0", stagger included). Original questions kept below.

1. **Theme imports `qs.config`.** The issue says Theme reads `reducedMotion` from
   `shell/config/`, but the `quickshell-qml` skill's table says `shell/theme/` may
   import "nothing from the shell". The design doc (§4.3.3, itself still proposed,
   §6 Q7) doesn't mention theme. OK for Theme to import Config, and fix the skill
   table to "config only"?
2. **`radiusPill` (`height / 2`) and `radiusSwitch` (`size / 2`)** aren't fixed
   numbers. Proposal: `function radiusPill(height) { return height / 2 }` and
   `function radiusSwitch(size) { return size / 2 }` in Theme, so components still
   take the rule from Theme. OK, or different?
3. **`stagger` under `reducedMotion`**: also 0? (Proposal: yes. With no motion there
   is nothing to stagger.)
