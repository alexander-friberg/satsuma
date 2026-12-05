---
title: chore(tooling): use the Qt 6 qmllint everywhere
labels: ready
depends: 
---

## Goal

Make every lint step run the Qt 6 linter. On this machine `/usr/bin/qmllint` is
Qt 5's (`qt5-declarative`): on Satsuma's files it prints nothing and exits 255, so a
lint "pass" with it proves nothing. Found in #1 (see its devlog).

## Scope

- `.claude/skills/quickshell-qml/SKILL.md` §6: lint command →
  `/usr/lib/qt6/bin/qmllint -I <Quickshell buildDir from shell/.qmlls.ini>`, plus the
  fresh-clone step (`touch shell/.qmlls.ini`, then run `qs -p shell/` once)
- `.claude/skills/open-pr/SKILL.md`: same command where qmllint is mentioned
- `.claude/settings.json`: allow rule for the Qt 6 binary (Alex reviews this in the PR)
- Optional: a small `scripts/lint.sh` wrapping the above, if it keeps the skills simpler

## Acceptance criteria

- [ ] Following the skill on a fresh clone gives real qmllint output for `shell/*.qml`
- [ ] Only the §2.5 singleton exception remains on the current files
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/issues/1-project-scaffold/devlog.md
- satsuma-design.md §2.5, §2.6
