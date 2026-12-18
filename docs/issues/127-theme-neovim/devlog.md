# #127 — devlog

Newest entry first.

---

## 2026-12-18 — visual check and tests

No mockup and no screenshot: checked through the resolved highlights of a real Neovim
window (own tmux server) with Alex's config. Alex to judge the look.
- Start: the accent is the palette's. A wallpaper change reaches the running window.
- After `:colorscheme catppuccin` the accent is still there.
- `Comment` and `String` are the same before and after a wallpaper change.
- No messages or errors. With Neovim closed the target logs `skipped`.

## 2026-12-18 — files outside the repo

Approved in the spec ("Permissions"): `~/.config/nvim/init.lua`, a marked
`satsuma-theme` block above the modeline comment. Backup: `init.lua.bak-satsuma`
(`init.lua.bak` was already there).

## 2026-12-18 — decisions

**Why / decision:** Agent decisions:
- **`Signal` autocmd** works on 0.13.0. Neovim survives SIGUSR1 without the loader too
  (tested with `--clean`).
- **The selection keeps its syntax colours:** `Visual` only gets a background, as the
  spec says syntax colours stay.
- **Float backgrounds are unchanged:** the spec's role table gives Neovim floats
  `surface`, but its Neovim row says accent only.
- **Plugin groups:** Telescope, mini.statusline's normal mode, and the terminal and oil
  floats. The other statusline modes keep their colours, because those tell the modes
  apart.
