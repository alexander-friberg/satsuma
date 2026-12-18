# Feature spec: wallpaper-driven theme sync ("theme-sync")

## Goal

When the wallpaper changes, the whole desktop takes its colors from it, not just the
Satsuma widgets. One palette, generated once, applied everywhere: Satsuma shell,
kitty, tmux, Neovim, Hyprland window border, GTK/Qt apps, Zen Browser and Spotify
(spicetify). Always dark. Calm, harmonious colors that fit the v2 glass design.

## What already exists (check first)

- waypaper sets the wallpaper.
- matugen already generates the palette the Satsuma widgets use for their accent.

**Before planning:** find how the widget accent is wired today (matugen config,
templates, where the output goes, how the shell picks it up). Record it in the plan.
This feature **extends that pipeline**. Do not build a second one.

## Decisions (made by Alex, don't revisit)

| Topic | Decision |
|---|---|
| Color engine | matugen, single source of truth |
| Scheme style | matugen default "tonal spot" (calm, harmonious) |
| Mode | Always dark |
| Trigger | waypaper `post_command`, plus a manual CLI (below) |
| Dull/grey wallpapers | Fall back to the fixed accent `#6d9863` |
| kitty + tmux scope | Accent **and** surfaces (background, cursor, selection, borders, tmux bar) follow the wallpaper. **The 16 ANSI colors stay fixed** (readability). |
| Neovim | Included: accent only (statusline, cursor line, selection, float borders). Syntax colors stay. |
| Hyprland window border | Included: active border = accent, inactive border = current grey outline `#909090`. |
| GTK / Qt apps | Included |
| Zen Browser | It's Firefox-based. Generated `userChrome.css`, applied on the next Zen restart. No extensions. |
| Chromium browsers | Out of scope (not used) |
| Spotify (spicetify) | Spotify running: live reload. Not running: apply quietly so it's themed on the next launch. Never restart Spotify or interrupt playback. |
| System | Arch Linux |
| Alex's own config files | The agent **may edit them directly** for this feature (see "Permissions") |

## Architecture

```
waypaper ──post_command──▶ satsuma-theme apply "$wallpaper"
                                │
                  locked? ──yes──▶ stop (log "locked")
                                │
                     dull wallpaper? ──yes──▶ matugen color hex "#6d9863"
                                │ no
                                ▼
                     matugen image <wallpaper> (dark, tonal spot)
                                │  renders every template, then runs each post_hook
                                ▼
   ~/.cache/satsuma/theme/   (all generated files + palette.json)
                                │
   post_hooks (each independent, each with a timeout):
     shell · kitty · tmux · nvim · hyprland · gtk/qt · zen(file only) · spicetify
```

### Single source of truth

- matugen renders **every** target from templates. No target computes its own colors.
- All generated output goes to `~/.cache/satsuma/theme/`. Each app's own config
  *includes* or *imports* the generated file from there; generated colors are never
  pasted into hand-written config.
- Also render `palette.json`: the resolved role colors plus the wallpaper path,
  whether the fallback was used, and a timestamp. It's for `satsuma-theme status`
  and debugging.
- Templates live in the repo (e.g. `theme/templates/`), and the matugen config
  references them. Check `matugen --version` and use the template syntax **for that
  version** (it changed between major versions). Start from the official
  `matugen-themes` templates where one exists.

### Role mapping (Material roles → app roles)

Use these consistently across all targets:

| App role | Material role |
|---|---|
| accent | `primary` |
| on-accent (text on accent) | `on_primary` |
| background (terminal, tmux, nvim floats) | `surface` |
| raised background (tmux bar, panels) | `surface_container` |
| foreground | `on_surface` |
| muted text | `on_surface_variant` |
| selection bg / fg | `primary_container` / `on_primary_container` |
| cursor | `primary` |
| inactive border | stays `#909090` (design rule) |
| active border / focus ring | `primary` |
| error | `error` |

ANSI 0–15 in kitty: keep the current values. Read them from the current kitty theme
and store them in the kitty template as literals.

### Contrast guard

After generation, check in the script (or a template filter):
- `on_surface` vs `surface` ≥ 7:1
- `primary` vs `surface` ≥ 3:1 (accent is used for UI marks, not body text)
- `on_primary` vs `primary` ≥ 4.5:1

If one fails, regenerate from the fallback `#6d9863` and log which check failed.

### Dull-wallpaper fallback

"Dull" = the wallpaper's source color has low chroma. Use matugen's JSON output
(source color) and compute chroma in HCT or OKLCH. Threshold: start at HCT chroma
< 16, keep it in one constant in the script, and log the measured value on every run
so it can be tuned. Below the threshold, use `matugen color hex "#6d9863"` instead of
`image`.

## The `satsuma-theme` CLI

A small script in the repo (e.g. `scripts/satsuma-theme`), linked into `~/.local/bin`.

| Command | Does |
|---|---|
| `apply <wallpaper>` | Full run: lock check → dull check → matugen → hooks |
| `color <hex>` | Theme from a fixed color instead of the wallpaper |
| `reapply` | Re-run the hooks from the cached files, without regenerating (used at login) |
| `lock` / `unlock` | While locked, `apply` does nothing (wallpaper changes keep the theme) |
| `status` | Prints the current source (wallpaper/color/fallback), lock state, accent hex, and the last run's per-target results |

Behavior:
- **Single instance:** use `flock` on a lock file in `~/.local/state/satsuma/`. If a
  run is already going, the new request replaces it (debounce, so quick wallpaper
  flicking doesn't queue ten runs).
- **Isolation:** each target's hook runs with a timeout (e.g. 5 s). One failing or
  missing app never blocks the others.
- **Logging:** one line per target per run to `~/.local/state/satsuma/theme.log`
  (ok / skipped (app not running) / failed + reason).
- **Login:** waypaper's restore at startup must not regenerate if nothing changed.
  Run `satsuma-theme reapply` from Hyprland's startup, so everything is themed from
  cache immediately.
- **Target time:** everything live is updated within ~2 s of picking a wallpaper.

## Per-target requirements

Check every reload mechanism below against the **installed version's** docs before
relying on it. Where a live reload doesn't work, fall back to "applies on next
launch" and write that down in the devlog.

### Satsuma shell
- Keep the existing widget accent behavior, now reading from the shared output.
- Theme's `accent` token becomes dynamic. Everything that used `#6d9863` (toggles,
  active icon chips) follows it. Color changes animate with the existing motion
  tokens (no hard jump).

### kitty
- Template → `~/.cache/satsuma/theme/kitty.conf` (background, foreground, cursor,
  selection, tab bar, borders; ANSI fixed).
- `kitty.conf` gets `include ~/.cache/satsuma/theme/kitty.conf` (after any other
  color settings).
- Live reload of all running kitty instances: kitty reloads its config on `SIGUSR1`
  (verify for the installed version). The alternative is `kitten @ set-colors --all
  --configured <file>` via remote control.

### tmux
- Template → `~/.cache/satsuma/theme/colors.tmux` (status bar, window status,
  active pane border, message/mode styles).
- `tmux.conf` sources it.
- Live: `tmux has-session 2>/dev/null && tmux source-file …` (skip quietly if no
  server is running).

### Neovim
- Template → a Lua file that sets highlight groups only for accent-related groups
  (StatusLine, CursorLine/CursorLineNr, Visual, FloatBorder, WinSeparator, Search,
  plus the matching plugin groups). It's applied **after** the colorscheme loads,
  and also on `ColorScheme` autocmd so switching colorschemes doesn't drop it.
- Live: Neovim has a `Signal` autocmd for `SIGUSR1`. Use it to re-source the file,
  and send SIGUSR1 to running nvim processes from the hook. Verify on the installed
  version; fallback is "applies on next start".

### Hyprland window border
- Template → a Lua module in `hypr/` (or a generated file it `require`s) setting
  the active border to `primary`. The inactive border stays `#909090`.
- Follow the `hyprland-lua` skill: check the 0.55+ Lua API for the installed version.
  After applying, check `hyprctl configerrors` and revert on error.
- Prefer applying at runtime (`hyprctl keyword` or the Lua-era equivalent) over a full
  `hyprctl reload`, if the API allows it. Find out which works and document it.

### GTK / Qt
- GTK 3/4: matugen's GTK template (`gtk.css` color definitions) for the libadwaita
  style. Install of a matching theme (e.g. adw-gtk3) is Alex's job (S4).
- Qt: generated color scheme for qt5ct/qt6ct, plus the config lines that select it.
- Running apps may need a restart; new apps pick it up. That's acceptable.

### Zen Browser (Firefox-based)
- One time: enable `toolkit.legacyUserProfileCustomizations.stylesheets` via
  `user.js` in the Zen profile, and create `chrome/userChrome.css`, which imports
  the generated `satsuma-colors.css`.
- Find the profile via Zen's `profiles.ini`. Check whether Zen is the native package
  or Flatpak (the paths differ).
- Template → CSS variables for Zen's toolbar, tab and sidebar colors. Find the current
  variable names with the Browser Toolbox for the installed Zen version; don't guess.
- Applies on next Zen restart. Never restart Zen automatically.

### Spotify (spicetify)
- One-time setup (Alex): install spicetify and give the user write access to the
  Spotify install as spicetify's docs describe for Arch. That needs sudo, so it's a
  stop point (S4): write the exact commands for Alex.
- Theme: if a spicetify theme is already active, keep it and generate its
  `color.ini` scheme. Otherwise use Sleek with the `matugen-themes` template.
- Hook:
  - Spotify running → live reload (`spicetify watch -s`, with a short timeout).
  - Not running → `spicetify apply -n`, so it's themed on next launch.
  - Never restart Spotify. If live reload fails, log it and leave the theme for the
    next launch.
- After Spotify updates, spicetify needs re-applying. `satsuma-theme status`
  should warn when the Spotify version changed since the last apply.

## Permissions for this feature

Alex has approved that the agent may **edit these files directly** for this
feature, overriding stop point S5 for these files only:

- `~/.config/kitty/kitty.conf`, `~/.config/tmux/tmux.conf` (or `~/.tmux.conf`)
- Neovim config (add the theme loader)
- `~/.config/hypr/hyprland.lua` (only to `require` the generated border module)
- `~/.config/waypaper/config.ini` (`post_command`)
- GTK `settings.ini` / `gtk.css` imports, qt5ct/qt6ct configs
- Zen profile: `user.js`, `chrome/userChrome.css`
- spicetify `config-xpui.ini`

Rules:
- Show each diff before writing it.
- Make a `.bak` copy of each file first.
- Keep edits minimal: an include/import line plus a clearly marked
  `# satsuma-theme` block.
- List every edited file in the devlog.
- Installing packages and anything needing sudo stays Alex's job (S4).

## Docs to update

- `satsuma-design.md`:
  - rule 1.2 now allows the active window border in `primary`
  - the accent is dynamic (fallback `#6d9863`)
  - new section on theme sync
- `tokens.md`: `accent` becomes dynamic, with `#6d9863` as fallback. Add the role
  mapping table.
- `dependencies.md`: matugen (pin version), spicetify, adw-gtk3/qt6ct (if used), and
  anything else added.

## Acceptance criteria

- [ ] Picking a new wallpaper in waypaper updates the shell, kitty (all windows),
      tmux, Neovim, the Hyprland border and new GTK/Qt apps within ~2 s.
- [ ] Zen shows the new colors after a restart. Spotify updates live if running,
      otherwise on next launch, with playback never interrupted.
- [ ] Terminal ANSI colors are identical before and after a wallpaper change.
- [ ] A grey/monochrome wallpaper produces the `#6d9863` fallback (shown in `status`).
- [ ] Contrast checks pass for every generated palette, and failures fall back.
- [ ] `lock` makes wallpaper changes leave the theme alone, and `unlock` + `apply`
      works again.
- [ ] `color <hex>` themes everything from that color.
- [ ] Quitting kitty, tmux, Spotify or Zen before a change: the change still succeeds,
      with those targets logged as skipped/next-launch.
- [ ] Changing the wallpaper 5 times quickly ends on the last one's theme, with no
      piled-up processes.
- [ ] After a reboot everything is themed from cache with no regeneration.
- [ ] `satsuma-theme status` shows source, accent, lock state and per-target results.

## How to deliver it (Satsuma workflow)

Split into issues in `docs/backlog/` (then `scripts/create-issues.sh`), each with
`depends on`:

1. Core: matugen config in the repo, `satsuma-theme` CLI, dull/contrast checks,
   logging, waypaper hook, shell reading the shared output
2. kitty + tmux
3. Neovim
4. Hyprland border
5. GTK / Qt
6. Zen
7. Spotify / spicetify

Issue 1 blocks the rest; 2–7 are independent of each other. Label the issues `ready`
except where they need Alex's installs (mark those `needs-alex` with the exact
commands). Then follow the normal SOP: plan, review gate, visual check where colors
are visible, PR and merge approval.
