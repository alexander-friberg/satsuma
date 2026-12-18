# #126 — devlog

Newest entry first.

---

## 2026-12-18 — visual check and tests

Compared: the top strip of a running kitty with tmux (`grim -g`) on two wallpapers, no
mockup. Matches: the tmux bar, session name and terminal background change together,
with no restart. Captures not committed (Alex's desktop).
`apply` takes 0.44 s with all three targets. kitty's resolved ANSI 0–15 are identical
before and after; no bad config lines. A new tmux server picks the colours up from
`~/.tmux.conf`. Both races from #125 re-tested with injected requests.

## 2026-12-18 — files outside the repo

Approved in the spec ("Permissions"), each with a `.bak` beside it:
- `~/.config/kitty/kitty.conf`: an include after `kitty-themes/nord.conf`
- `~/.tmux.conf`: a `source-file -q` after the `--- Theme ---` styles

## 2026-12-18 — decisions

**Why / decision:** Agent decisions:
- **The tmux bar has a background now** (`surface_container`, from the spec's role
  table); it was transparent.
- **Inactive pane and window borders** are `#909090`, the spec's inactive border.
- **tmux popups** (Alex's session and window pickers) get `surface` with an accent
  border too; the spec doesn't name them, and they would have stayed grey.
- **SIGUSR1** ends a process that has no handler, so the hook reads the signal masks in
  `/proc` first. kitty takes it through a signalfd, so a blocked signal counts.
- kitty's `background_opacity` 0.8 is unchanged, so the background is tinted glass.
