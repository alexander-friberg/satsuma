# #130 — devlog

Newest entry first.

---

## 2026-12-18 — visual check and tests

Compared: a throwaway headless Zen 1.23.4 (own profile, Alex's Zen not touched) with and
without the file, by screenshot and computed colours. No mockup.
Matches: window background, sidebar, search field, text and accent take the palette.
A private window keeps Zen's own colours. Not seen: Alex's real window, which changes
at its next restart.

## 2026-12-18 — files outside the repo

Approved in the spec ("Permissions"), profile `182sjij8.Default (release)` (the one
locked in `installs.ini`):
- `chrome/userChrome.css`: our import replaces Noctalia's, which pinned its last
  colours. Backup: `userChrome.css.bak`.
- `user.js`: already had the stylesheet pref; unchanged.

`chrome/userContent.css` still imports Noctalia's old colours for `about:` pages. It
isn't in the spec's list, so it was left alone; Alex to decide.

## 2026-12-18 — decisions

**Why / decision:** Agent decisions:
- **Only variables, no restyling.** Noctalia's file also recoloured icons, buttons and
  menus one by one; those go back to Zen's own rules, which derive from the variables.
- **Names read from the package** instead of the Browser Toolbox: the same stylesheets,
  without needing Alex's window. Several names in Noctalia's file are no longer used.
- **The palette overrides Zen's own workspace gradients**, which set the same
  variables.
- **Private windows** are left out, so they stay recognisable.
