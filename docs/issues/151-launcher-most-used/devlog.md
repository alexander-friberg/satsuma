# #151 — devlog

Newest entry first.

---

## 2026-12-29 — visual check

Compared: the live launcher with an empty search (`grim -g`) vs
`docs/design/v2/context-launcher.png`.
Matches: the layout is unchanged; the rows are now Zen Browser, ZenNotes, Prism Launcher,
Vesktop, Aseprite, PhotoCraft, the order of Noctalia's counts.
Differences: none new.
Tested in an offscreen copy with its own state folder: no counts (by name), Noctalia's
counts, 30 launches in a row of a dummy app, the counts after a restart, a malformed file
(by name).
Not tested live: launching an app from the card, a second monitor.
Not committed: the capture (Alex's desktop shows around the card).

## 2026-12-29 — what counts as use

**What happened:** Alex asked for the most commonly used apps; nothing recorded launches.

**Why / decision:** Agent decisions, Alex to confirm:
- Only launches through the shell count (launcher, arc, keys 1–5). Apps opened by
  Hyprland binds (SUPER + Return, SUPER + F) or a terminal don't.
- Total launches, with no fading over time.
- Typed searches keep their ranking; launches only break ties.
- The first counts come from Noctalia's history, so the list is useful at once. The first
  launch writes them to `launches.json`; Noctalia's file is only read.

**Follow-up:** none
