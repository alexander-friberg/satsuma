# #131 — feat(theme): Spotify follows the wallpaper (spicetify)

Issue: https://github.com/alexander-friberg/satsuma/issues/131
Branch: `feat/131-theme-spotify`

## Goal

Spotify takes the palette on its next start, and Alex is told when an update removed
spicetify's patch. Live reload is an open question (below).

## References

- Spec: `docs/design/satsuma-theme/satsuma-theme.md` (Spotify, Permissions)
- Design doc §3.8; tokens.md → Theme-sync roles
- Mockups to compare: none

## Approach

1. `theme/templates/spotify.ini` (a `[Satsuma]` scheme), listed in
   `theme/matugen.toml`; the active theme's `color.ini` links to the generated file.
2. `hook_spotify`: `spicetify refresh -n`.
3. `satsuma-theme status` warns when Spotify isn't patched or its version changed.
4. Small notes from #128's review (tokens.md, visual-check skill, path quoting).

## New dependencies

spicetify 2.46.3 (already installed by Alex).

## Edge cases to test

Spotify not patched, updated since, spicetify missing, no backup.

## Open questions

**Q1 (Alex): live colours while Spotify runs.** See the devlog.
