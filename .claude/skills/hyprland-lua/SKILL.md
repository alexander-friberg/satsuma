---
name: hyprland-lua
description: How to change Satsuma's Hyprland config (Lua API, 0.55+) safely - token mapping, layer rules for the shell, checking and reloading without breaking Alex's session. Use whenever touching anything under hypr/.
---

# Hyprland Lua config in Satsuma

Hyprland moved its config to Lua in 0.55 and the API is still changing. **Never write
`hl.*` calls from memory.**

## 0. Know the version

- `hyprctl version` for the installed version; the tested version is in
  `docs/dependencies.md`.
- Use the wiki for that version: `https://wiki.hypr.land/<version>/...` (pages for
  older versions are kept under versioned paths). Search the wiki before guessing a
  field name.

## 1. Layout

- `hypr/satsuma.lua` is Satsuma's Hyprland module: a `T` table mirroring the tokens
  it uses, then frame, animations and layer rules. Keep it one file: a `require`
  inside a required file resolves against `hyprland.lua`'s folder, not the repo
  (#9). Alex loads it last with
  `pcall(require, "/home/alex/projects/satsuma/hypr/satsuma")`.
- Syntax check without touching the session: `luac -p hypr/satsuma.lua`, plus a dry
  run with stubbed `hl.*` functions (#9 devlog).
- Exact field names: `/usr/share/hypr/stubs/hl.meta.lua`.
- Alex's own `~/.config/hypr/hyprland.lua` decides whether and how these modules are
  loaded. **Never edit files outside the repo.** If the repo modules need to be wired
  in, tell Alex the exact line(s) to add, and stop.

## 2. Values come from tokens

| Token | Hyprland |
|---|---|
| `strokeFrame` 1 | `general.border_size` (`math.max(1, px(…))`) |
| `accent` (dynamic) | `general["col.active_border"]`: `~/.cache/satsuma/theme/hypr.lua`, else `rgb(6d9863)` (#128) |
| `frameInactive` `#909090` | `general["col.inactive_border"]` (`rgb(909090)`) |
| `radiusFrame` 10 | `decoration.rounding` |
| `easeEnter` / `easeExit` | curves `satsuma_enter` / `satsuma_exit` via `hl.curve` (beziers in tokens.md) |
| `durFast` / `durNormal` / `durMax` | animation `speed` 1.5 / 2.5 / 3.5 (deciseconds) |

Same rule as QML: a value not in `tokens.md` gets added there first, with Alex's OK.

## 3. Shell layers

Shell surfaces have fixed namespaces: `satsuma-bar`, `satsuma-overlay`,
`satsuma-card`, `satsuma-launcher`, `satsuma-popup`. Layer rules (`hl.layer_rule`) target these, e.g.
blur on `satsuma-overlay`. Check the current layer-rule effect names in the wiki;
`hyprctl layers` shows the live namespaces.

## 4. Keybinds that call the shell

Binds run `qs -p <repo>/shell ipc call satsuma <function>` (see `quickshell-qml` §5).
Don't take a key combination Alex already uses: check `hyprctl binds` first, and any
new keybind is a question for Alex (design doc §6).

## 5. Apply safely (it's Alex's live session)

- Hyprland reloads the config by itself when a loaded file under `hypr/` is saved.
- One option at runtime, no reload: `hyprctl eval 'hl.config({ … })'` (0.57). It changes
  only the given keys. A bad value is refused, but stays in `hyprctl configerrors` until
  the next valid call (`hl.config({})` is enough).

1. Read back your Lua for syntax mistakes before applying anything.
2. `hyprctl reload` applies it. This **asks Alex** (permission rule): say what
   changed and why before running it.
3. Right after: `hyprctl configerrors`. Any error: revert the change immediately,
   reload again, and log it in the devlog.
4. Check the effect (`hyprctl getoption <option>` where available, or `visual-check`).

Never disable animations, blur or input settings globally to "test something"
without asking.
