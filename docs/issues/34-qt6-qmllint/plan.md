# #34 — chore(tooling): use the Qt 6 qmllint everywhere

Issue: https://github.com/alexander-friberg/satsuma/issues/34
Branch: `chore/34-qt6-qmllint`

## Goal

Every lint step runs the Qt 6 linter with Quickshell's import dir, the same way, so a
"pass" means something. `/usr/bin/qmllint` here is Qt 5's: on Satsuma's files it
prints nothing and exits 255 (#1 devlog).

## References

- Design doc sections: §2.5 (Definition of done: qmllint, the singleton exception),
  §2.6 (permission rules)
- docs/issues/1-project-scaffold/devlog.md
- Tokens / mockups: none (tooling)

## Approach

1. `scripts/lint.sh [files]`: `/usr/lib/qt6/bin/qmllint -I <buildDir from
   shell/.qmlls.ini>`, from `shell/`; no arguments = every `.qml`. Exit 1 on any
   warning besides the singleton exception, on a missing Qt 6 binary, or a missing
   import dir (then it prints the fresh-clone step).
2. Point everything at it: `quickshell-qml` skill §6 (with the fresh-clone step and
   the inline-disable rule from #18), `open-pr` skill, `reviewer` agent checklist,
   design doc §2.5, `docs/dependencies.md`.
3. `.claude/settings.json`: allow `scripts/lint.sh` (bare and with arguments) only, not
   the Qt 6 binary itself (its `--fix`/`--json` write files); drop the Qt 5 `qmllint *`
   rule (Alex reviews this file in the PR).

## New dependencies

None.

## Edge cases to test

- All current files → only singleton warnings → exit 0.
- A file with a real warning → exit 1.
- Fresh clone (no `.qmlls.ini`) → exit 1 with the setup step.

## Open questions

None. Agent decision (Alex's standing instruction): the script is the one entry
point (the issue's "optional" item), so the skills stay short.
