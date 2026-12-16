# #17 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — implementation and tests

**What happened:** Built `services/Apps.qml`.
- First run listed 0 apps: `DesktopEntries` only scans on first access, and the test
  read it for the first time 2 s in. Touched at start, 48 apps (49 with the test
  entry) within ~1 s. The launcher must touch `Apps` at shell start (plan).
- Queries against Alex's apps, top results: "fire" → Firefox; "term" → kitty;
  "kit" → kitty, Krita; "nvim" → Neovim; "brow" → Zen Browser, then other
  browsers / file managers by keyword; "music" → music apps; "fi" → Firefox
  first; "zzzq" → nothing; "" → all by name.
- The first version let any letters-in-order match through: "set" ranked Aseprite
  and Easy Effects first, "kit" also matched an unrelated long name. Now such a match
  is dropped when more letters are skipped than matched; "set" → settings apps.
  Trade-off: "ff" no longer finds Firefox.
- Fake list: "fi" → Firefox, File Roller, Thunar File Manager; "web" → Firefox (by
  keyword); "frf" → Firefox; "archive" → File Roller (by description).
- Launch: unknown id → false. A throwaway entry (`sh -c "…; exec sleep 20"`, through a
  test `XDG_DATA_DIRS`, no window) started, and was still running after the test
  shell quit, parented to systemd: detached. Killed afterwards.
qmllint: only the singleton exception.

**Why / decision:** Agent decisions in plan.md "Open questions".

**Follow-up:** #31 (launcher card: touch `Apps` at start, show 4–6 rows)

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
