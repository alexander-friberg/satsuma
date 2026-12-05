# #1 — chore: project scaffold for the Quickshell shell

Issue: https://github.com/alexander-friberg/satsuma/issues/1
Branch: `chore/1-project-scaffold`

## Goal

Create the empty `shell/` structure every later issue builds on, a config singleton
with the user-setting defaults, a working `qmllint` setup, the vendored Lucide icons,
and pinned Quickshell / Hyprland versions.

## References

- Design doc sections: §1.4 (icons), §4.1 (versions), §4.2 (layout), §4.3 (rules,
  esp. 4.3.4 config separate from code), §2.5 (DoD)
- Mockup files (`docs/design/…`): none
- Tokens used: none in QML. `tokens.md` §Icons for the Lucide name list (32 icons).
- Mockups to compare (for `visual-check`): none (nothing visible; `shell.qml` shows
  no surface)

## Approach

1. `shell/shell.qml`: root `Scope {}` from `import Quickshell`, no surface.
   (Quickshell v0.3 guide, multi-file example uses `Scope` as root.)
2. Folders from §4.2: `shell/{theme,components,modules,services,config,assets/icons}`.
   Empty ones get a `.gitkeep` until their first file lands.
3. `shell/config/Config.qml`: `pragma Singleton`, root `Singleton` with
   - `reducedMotion: false`
   - `revealOnEdgeHover: false`
   - `launcherApps: []` (empty; filling it is §6 Q3, not this issue)
   Imported elsewhere as `import qs.config`. Referenced once from `shell.qml` only if
   needed to prove the import resolves (no visible effect).
4. qmllint: empty `shell/.qmlls.ini` (Quickshell fills it with the managed config on
   run; gitignored per Quickshell docs because its content is machine-specific).
   Document the exact lint command in the devlog after verifying it resolves
   `Quickshell` and `qs.*` imports.
5. Lucide: download the latest Lucide release from GitHub (into the scratchpad), copy
   the 32 SVGs listed in `tokens.md` into `shell/assets/icons/` unchanged, plus the
   Lucide `LICENSE` (ISC) as `shell/assets/icons/LICENSE`. Record the release tag.
6. `docs/dependencies.md`: pin quickshell 0.3.2, hyprland 0.57.2, qt6-declarative
   (qmllint) 6.12.1, Lucide release; mark jq/grim/gh as installed.
7. Verify: `qs -p shell/` starts with no errors/warnings, `qmllint` clean.

## New dependencies

None to install. Lucide is vendored (already listed as planned in
`dependencies.md`); quickshell, qmllint, jq, grim, gh are already installed and only
get their versions/status recorded.

## Edge cases to test

DoD edge cases (battery, network, monitors, notifications, workspaces, scale) are
N/A: nothing runs or draws yet. Issue-specific:
- `qs -p shell/` from the repo root starts and exits cleanly (no QML warnings).
- `qmllint` resolves `Quickshell` and `qs.config` imports (no "unresolved import").
- Every icon name in `tokens.md` has a matching SVG (scripted check).

## Open questions

None.
