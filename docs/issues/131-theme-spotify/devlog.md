# #131 — devlog

Newest entry first.

---

## 2026-12-18 — pinned

**What happened:** Alex approved live colours through an extension. It was installed and
tested once in the real Spotify, without a clear result. Alex then pinned the work.

**Follow-up:** [status.md](status.md) has the state, what is installed and the next steps.

## 2026-12-18 — open: live colours in a running Spotify

`spicetify watch -s` (the spec's way) connects to Spotify's debugging port, so Spotify
would always have to run with `--remote-debugging-port=9222 --remote-allow-origins=*`.
Any local program, and possibly any web page, could then control it. It also reloads
the whole Spotify window; whether music keeps playing is untested.
Until Alex decides, colours apply on the next start, the spec's own fallback.
Proposal: a small spicetify extension that re-reads `colors.css` while Spotify runs: no
port and no reload. Needs testing in a running Spotify.

## 2026-12-18 — tests

On a scratch copy of the installed Spotify 1.3.12 with its own spicetify config: two
palettes reached `colors.css`; not patched, updated since the patch, no backup and no
spicetify each give the right message. Alex's Spotify isn't patched yet, so **nothing
has been seen in the real app**. No visual check is possible before that.

## 2026-12-18 — mistake: the first trial replaced spicetify's backup

**What happened:** spicetify keeps its backup in `~/.local/state/spicetify`, not in its
config folder. The first trial isolated only the config, so it replaced the backup
there (Spotify 1.3.4, already out of date) with one of 1.3.12. The new files are
identical to the installed `Apps/*.spa`. Later trials isolated `XDG_STATE_HOME` too.

**Follow-up:** none; `spicetify backup apply` makes a new backup anyway.

## 2026-12-18 — files outside the repo

- `~/.config/spicetify/Themes/marketplace/color.ini`: now a link to the generated
  scheme; it held only an empty `[Marketplace]`. Backup: `color.ini.bak`.
- `config-xpui.ini`: unchanged.

## 2026-12-18 — decisions

**Why / decision:** Agent decisions:
- **`refresh -n` instead of `apply -n`:** 0.1 s against 5.5 s, which is over the hook's
  5 s limit. `refresh` is enough for colours once Spotify is patched.
- **The `marketplace` theme stays**, as the spec asks; the scheme works with it. A
  colour scheme picked inside Marketplace may override it (not tested).
