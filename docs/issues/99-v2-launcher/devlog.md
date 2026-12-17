# #99 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: the launcher opened by IPC (empty query: the first apps alphabetically;
not committed) vs v2/context-launcher.png.
Matches: glass card with the larger radius and shadow, the 44 search pill with the
muted glyph, `APPLICATIONS`, 40 px rows with app chips, names and kinds right
(Utilities, Settings, App Launcher…), the first row filled with `↵`, the footer
under a separator.
Not checked live: typing (the keyboard goes to the launcher on Alex's session).

## 2026-12-17 — decisions

**What happened:** The launcher keeps Card (title slot = search field), with the
launcher's own look passed in.

**Why / decision (agent decisions):**
- Card takes `padding`, `cornerRadius`, shadow and `separated` instead of a second
  card component; the defaults keep every other card unchanged.
- The app chip shows the category glyph (as v1 did, and as the mockup's chips look);
  apps' own icons stay out of the shell's look.
- Kind: the generic name, falling back to the category label (an entry without a
  generic name would otherwise show nothing).
- Footer gap 10 around the separator and hint gap 16: measured on the mockup.
- The section label hides with no results; the footer stays.

**Follow-up:** —
