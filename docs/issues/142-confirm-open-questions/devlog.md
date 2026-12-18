# #142 — devlog

Newest entry first.

---

## 2026-12-18 — both confirmed

**Why / decision:** Alex confirmed both: keep every font size, and make layer rule 4.3.3
official.

**Checked:** the `qs.*` imports in `shell/`. Components import only `Theme`, and nothing
imports upward. One service, `ShellState.qml`, reads a spacing and a duration from `Theme`.
That points down, so the rule allows it, but the table in the `quickshell-qml` skill lists
only Quickshell modules for services. Left as it is.
