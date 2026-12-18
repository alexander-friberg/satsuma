# #129 — devlog

Newest entry first.

---

## 2026-12-18 — tests and visual check

- **Alex's session, no window shown:** GTK 3 and GTK 4 report `adw-gtk3-dark` and the
  palette's window, accent and selection colours. A Qt 6 test app gets the palette through
  qt6ct (with `QT_STYLE_OVERRIDE` unset, as after the next login).
- **GTK 3 widgets** were rendered on an invisible display with two palettes and looked at:
  glyph's pills, font and red stay. GTK 4 was checked by colour values only.
- **Not seen:** real apps (Thunar, pavucontrol, Dolphin, OBS). Dolphin may also read KDE's
  own colour settings.
- **Qt disabled text** uses the muted role and looks close to enabled text: check it in a
  real app.
- GTK prints a warning about a missing `noctalia.css`. Glyph's file imports it; not ours.

## 2026-12-18 — white text on "suggested" buttons

**What happened:** adw-gtk3 hardcodes white text on GTK 3 suggested buttons, unreadable on
a light accent.

**Why / decision:** our file sets the text and the background together, the same for every
state and place. Setting only the text failed two reviews: the themes change the background
on overlays (`.osd`), in lists, in selection-mode header bars, on hover and for flat
buttons. Flat suggested buttons are therefore filled too.

Disabled ones use muted colours, not opacity: GTK 3 reported `opacity: 0.5` but didn't draw
it in some containers.

**Checked:** 8 states in 6 containers, flat and not, in two palettes, by rendered background
and text colour. Lowest contrast 5.3:1 in GTK 3 and 5.9:1 in libadwaita. libadwaita also
fades disabled buttons itself, so those are lower on screen than measured. The first
libadwaita runs read an old frame, so the states are now set before the first draw.

## 2026-12-18 — files and settings outside the repo

- `~/.config/gtk-3.0/gtk.css` and `gtk-4.0/gtk.css`: were links to glyph's files, now small
  files with two imports. `gtk.css.bak` keeps the link. Glyph's files are unchanged, and
  its `rice` script leaves real files alone.
- `~/.config/gtk-3.0/settings.ini`: theme `Adwaita-dark` → `adw-gtk3-dark` (`.bak`).
- `gsettings` `org.gnome.desktop.interface gtk-theme`: the same change. Not in the spec's
  Permissions list; Alex approved it. Undo: set it to `Adwaita-dark`.
- `~/.config/qt6ct/qt6ct.conf`: new.
- `~/.config/hypr/env.lua`: `QT_STYLE_OVERRIDE` removed earlier (#138's devlog).

## 2026-12-18 — decisions

**Why / decision:** Agent decisions:
- Glyph colours written directly into its rules (Thunar's file area and sidebar, the
  scrollbar) stay black and white, as noted on the issue.
- Error and destructive colours stay glyph's red.
- Qt style Fusion: it follows the palette completely and ships with Qt.
