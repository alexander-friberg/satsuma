---
title: feat(theme): GTK and Qt apps follow the wallpaper
labels: needs-alex
depends: theme-core
---

## Goal

New GTK 3/4 and Qt apps open in the palette's colours.

## Scope

- GTK template with the libadwaita colour definitions, imported from `gtk.css`
- qt6ct colour scheme and the config lines that select it
- Apps that are already running may need a restart

## Acceptance criteria

- [ ] A newly opened GTK 3, GTK 4 and Qt 6 app uses the new colours
- [ ] Existing GTK rules Alex wants to keep still apply
- [ ] Definition of done (satsuma-design.md §2.5)

## References

- docs/design/satsuma-theme/satsuma-theme.md

## Notes

- **Install (Alex):** `sudo pacman -S adw-gtk-theme qt6ct`
- **Q1:** `~/.config/gtk-3.0/gtk.css` and `gtk-4.0/gtk.css` are symlinks into `~/.config/quickshell/glyph/term/`, a black-and-white theme with its own shapes. Proposal: replace the links with small files that import glyph's css and then our colours, so the shapes stay and glyph isn't edited. Glyph also hardcodes some colours in its rules, and those would stay black and white.
- **Q2:** `~/.config/hypr/env.lua` sets `QT_STYLE_OVERRIDE=kvantum`, but kvantum isn't installed, and it overrides qt6ct's style. Proposal: Alex removes that line.
- qt5ct is left out unless Alex uses Qt 5 apps.
