---
title: feat(theme): Zen Browser follows the wallpaper
labels: ready
depends: theme-core
---

## Goal

Zen's toolbar, tabs and sidebar use the palette after its next restart.

## Scope

- Template: CSS variables for Zen 1.23.4, names taken from the installed version
- `userChrome.css` in the profile imports the generated file; the stylesheet pref is set in `user.js`
- Hook: file only, logged as next-launch; never restart Zen

## Acceptance criteria

- [ ] After a restart Zen shows the new colours
- [ ] Existing `user.js` and `chrome/` content still works
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/satsuma-theme/satsuma-theme.md

## Notes

- Native package (`zen-browser-bin`). The profile in use is `~/.config/zen/182sjij8.Default (release)` (locked in `installs.ini`), although `profiles.ini` marks another as default.
- That profile already has a `user.js` and a `chrome/` folder: read them first and add to them.
