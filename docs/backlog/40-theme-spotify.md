---
title: feat(theme): Spotify follows the wallpaper (spicetify)
labels: ready
depends: theme-core
---

## Goal

Spotify takes the palette: live when running, else on next launch. Playback is never interrupted.

## Scope

- Generated `color.ini` scheme for the active spicetify theme
- Running: `spicetify watch -s` with a short timeout; not running: `spicetify apply -n`
- `satsuma-theme status` warns when Spotify's version changed since the last apply

## Acceptance criteria

- [ ] Running Spotify changes live, with playback uninterrupted
- [ ] Not running: themed on next launch
- [ ] The version warning shows after a Spotify update
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/satsuma-theme/satsuma-theme.md

## Notes

- spicetify 2.46.3 is installed. Spotify comes from spotify-launcher in `~/.local/share`, writable by Alex, so no sudo is needed.
- The active theme is `marketplace`, where Marketplace manages the colours itself. Check whether a generated scheme works there; if not, ask Alex before switching to Sleek.
- `Apps/xpui.spa` is still packed, so spicetify looks unapplied at the moment; a first `spicetify backup apply` may be needed while Spotify is closed.
