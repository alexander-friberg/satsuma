# #1 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — Alex: singleton qmldir warning is a known DoD exception (option b)

**What happened:** Alex chose option b. Added the exception to `satsuma-design.md`
§2.5. Lint command used for this issue. On a fresh clone run `touch shell/.qmlls.ini`
(it is gitignored), then `qs -p shell/` once so Quickshell
fills `shell/.qmlls.ini` with its build dir:

```sh
cd shell && /usr/lib/qt6/bin/qmllint \
  -I "$(sed -n 's/^buildDir="\(.*\)"/\1/p' .qmlls.ini)" shell.qml config/Config.qml
```

Use the **Qt 6** binary: `/usr/bin/qmllint` on this machine is Qt 5's (qt5-declarative).
Result: `shell.qml` clean; `config/Config.qml` only the known singleton warning.

**Why / decision:** the warning can't be silenced (see entry below); the shell itself
loads the singleton fine.

**Follow-up:** the `quickshell-qml` skill and `.claude/settings.json` still say plain
`qmllint`, which resolves to the Qt 5 binary here (flagged to Alex in the PR).

## 2026-12-05 — option a (qmllint disable directive) does not work

**What happened:** Alex chose option a. The warning
`Type Config not declared as singleton in qmldir but using pragma Singleton [import]`
has **no line number**, so `// qmllint disable import` doesn't reach it. Tried it at
the top of the file, inline on `pragma Singleton`, after the pragma and right before
the `Singleton {` root: always 1 warning. Also tried linting real (non-symlink)
copies of Quickshell's build dir, with the generated `qmldir` next to the file:
same warning. (Side note: any comment line that starts with the word "qmllint" is
parsed as a directive, so explanatory comments must not start with it.)

**Why / decision:** reverted; back to Alex.

**Follow-up:** none yet

## 2026-12-05 — Alex: accept the Qt mismatch warning for now

**What happened:** after `pacman -Syu` Arch still ships `quickshell 0.3.2-1` (built
against Qt 6.12.0) and the warning stays.

**Why / decision:** Alex chose to wait for Arch's rebuild instead of building
locally. The warning is accepted for this issue; the config loads without errors.

**Follow-up:** once `quickshell` ≥ `0.3.2-2` lands, confirm the warning is gone.

## 2026-12-05 — stopped: Qt mismatch (S4) and singleton lint warning (S1)

**What happened:**

1. `qs -p shell/` loads the config (`Configuration Loaded`, Config singleton reads
   `reducedMotion = false`) but always prints:
   `WARN: Quickshell was built against Qt 6.12.0 but the system has updated to Qt
   6.12.1 without rebuilding the package. This is likely to cause crashes, so the
   quickshell package must be rebuilt.`
   Installed: `quickshell 0.3.2-1` (Arch repo), `qt6-declarative 6.12.1-1`.
2. `/usr/bin/qmllint` is the **Qt 5** linter (`qt5-declarative`, "qmllint 1.0"): it
   prints nothing and exits 255 on Qt 6 files. The Qt 6 linter is
   `/usr/lib/qt6/bin/qmllint` (6.12.1).
3. With the Qt 6 linter, using the Quickshell-generated build dir as import path
   (`buildDir` in `shell/.qmlls.ini`, created after one `qs -p shell/` run):
   `shell.qml` lints clean, but `config/Config.qml` always gives
   `Type Config not declared as singleton in qmldir but using pragma Singleton [import]`.
   Quickshell generates `qs/config/qmldir` (`singleton Config 1.0 Config.qml`) in its
   VFS, but the VFS files are symlinks and qmllint looks for the qmldir next to the
   real file. Tried: `-i <generated qmldir>`, running from inside the VFS folder:
   same warning. Tried a real `shell/config/qmldir`: Quickshell then stops
   generating the `qs.config` module and `import qs.config` fails. Reverted.

**Why / decision:** waiting for Alex (see issue comment).

**Follow-up:** none yet

## 2026-12-05 — Lucide `music` renamed upstream

**What happened:** Lucide 1.87.0 (https://github.com/lucide-icons/lucide/releases/tag/1.87.0)
has no `music.svg`. The icon is now `eighth-notes`, with `music` as a deprecated alias
(same glyph).

**Why / decision:** vendored `eighth-notes.svg` as `shell/assets/icons/music.svg` so
the file name matches the token list in `tokens.md`. No design change.

**Follow-up:** none
