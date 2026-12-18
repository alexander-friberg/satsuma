# #129 — feat(theme): GTK and Qt apps follow the wallpaper

Issue: https://github.com/alexander-friberg/satsuma/issues/129
Branch: `feat/129-theme-gtk-qt`

## Goal

Newly opened GTK 3, GTK 4 and Qt 6 apps use the palette. Glyph's shapes and font stay.

## References

- Spec: `docs/design/satsuma-theme/satsuma-theme.md` (GTK / Qt, Permissions)
- Design doc §3.8; tokens.md → Theme-sync roles
- Mockups to compare: none

## Approach

1. `theme/templates/gtk.css`: the libadwaita and adw-gtk3 colour names. The user's
   `gtk.css` imports glyph's file first, then ours.
2. `theme/templates/qt6ct.conf`: a qt6ct colour scheme, selected in `qt6ct.conf`.
3. `hook_gtk`: nothing to run; logged as "applies to newly opened apps".
4. GTK theme `adw-gtk3-dark`, in `settings.ini` and the system setting.

## New dependencies

adw-gtk-theme and qt6ct (installed by Alex).

## Edge cases to test

Text on the accent; glyph's rules still apply; a second palette; glyph's `rice` script.

## Open questions

None. Alex approved replacing the `gtk.css` links, removing `QT_STYLE_OVERRIDE` and
switching the system GTK theme on 2026-12-18. qt5ct is left out: the issue includes it
only if Alex uses Qt 5 apps.
