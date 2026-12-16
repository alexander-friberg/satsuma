# #34 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — implementation and tests

**What happened:** Added `scripts/lint.sh` and pointed the skills, reviewer,
design doc §2.5, dependencies and settings at it.
- All 32 `.qml` files: only the singleton exception (Config, Theme, the services) →
  "lint: ok (32 files)", exit 0. The inline PanelWindow disables (#18) hold.
- A scratch file with an unqualified name → the warning plus "1 warning(s)
  besides the known exceptions", exit 1.
- A copy of the repo without `shell/.qmlls.ini` → "no Quickshell import dir yet"
  with the `touch … && qs -p shell/` step, exit 1.
- `.claude/settings.json` still parses.

**Why / decision:** One entry point keeps the skills and reviewer short.

**Follow-up:** the visual-check skill's `hyprctl dispatch workspace 9` needs the Lua
form `hyprctl dispatch 'hl.dsp.focus({ workspace = 9 })'` (#18 devlog); not this
issue's scope.

## 2026-12-16 — review fix: lint can't write files

Reviewer FAIL: Qt 6 qmllint writes files (`--fix` rewrites QML, `--json <path>`,
`--write-defaults`), and both the direct-binary allow rule and the script's argument
passthrough let that run without a prompt.

- `scripts/lint.sh` passes `--` before the file list, so options become file names
  (`scripts/lint.sh --fix theme/Theme.qml` → "Failed to open file --fix", exit 1,
  no files changed). It also strips a leading `shell/`, so `git diff --name-only`
  output works.
- settings.json: dropped `Bash(/usr/lib/qt6/bin/qmllint *)`; `scripts/lint.sh*` became
  `scripts/lint.sh` + `scripts/lint.sh *`. Alex approved both.

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
