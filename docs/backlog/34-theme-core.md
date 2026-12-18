---
title: feat(theme): theme-sync core, the satsuma-theme CLI and one shared palette
labels: ready
depends: 
---

## Goal

One palette per wallpaper, generated once by matugen and shared by every target. The shell reads it. This extends the #121 pipeline and replaces `scripts/set-wallpaper.sh`; there is no second one.

## Scope

- matugen config and templates in the repo; all output in `~/.cache/satsuma/theme/`, including `palette.json` (roles, wallpaper, fallback used, timestamp)
- `scripts/satsuma-theme`: `apply`, `color`, `reapply`, `lock`, `unlock`, `status`; linked into `~/.local/bin`
- Tonal spot, always dark; dull check (HCT chroma < 16, one constant, value logged); contrast guard; both fall back to `#6d9863`
- Single instance with `flock`, newest request wins; each hook isolated with a timeout; one log line per target in `~/.local/state/satsuma/theme.log`
- Shell: `accent` = `primary`, a new on-accent token = `on_primary`; colour changes animate with the motion tokens
- waypaper `post_command` and the login line switch to `satsuma-theme`
- Docs: design doc §1.2 and a theme-sync section, tokens.md (dynamic accent, role table), dependencies.md

## Acceptance criteria

- [ ] Picking a wallpaper updates the shell within ~2 s
- [ ] A grey wallpaper gives the `#6d9863` fallback, shown in `status`
- [ ] Contrast checks pass for every wallpaper in `~/wps`; a failure falls back
- [ ] `lock`, `unlock` and `color <hex>` work as specified
- [ ] Five quick changes end on the last one's theme, with no processes left over
- [ ] `reapply` themes from cache without running matugen
- [ ] `status` shows source, accent, lock state and per-target results
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/satsuma-theme/satsuma-theme.md
- docs/issues/121-accent-from-wallpaper/ (today's pipeline)
- skill: quickshell-qml

## Notes

- matugen 4.2 returns its own blue `#4285f4` (high chroma) for images with no usable colour, 13 of those in `~/wps`. The chroma check alone misses them: pass `--fallback-color`.
- White on tonal-spot `primary` is about 1.7:1, so toggle knobs and active chip icons must use `on_primary`.
- `matugen color hex "#6d9863"` gives `primary` `#a4d397`, not `#6d9863` itself.
