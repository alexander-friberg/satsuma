# #121 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check and testing

Compared: the Wi-Fi card's title row (`grim -g`) in the live shell after
`set-wallpaper.sh`. No mockup.
Matches: the toggle follows at once, with no restart: mountain-side → gold
`#a69015`, beach → pink, `--accent '#6d9863'` → the designed green. White knob
readable on each.
Script, all wallpapers in `~/wps`: one accent each; greyscale ones give the green
fallback hue (`#5fa055`) instead of matugen's default blue; the `.mp4` leaves the
theme unchanged (matugen can't read videos). `--accent red` is refused.
**Found and fixed:** the FileView didn't see theme.json when it was created after the
shell loaded ("File does not exist" in `qs log`), so the script now calls
`satsuma reloadTheme` over IPC after writing.
Side check: `qs log` had `appName of undefined` warnings from NotificationPopups.
These came from the in-between edit during #119 (live reload); a new popup on the
merged code logs nothing.
Left in place: theme.json is set from the current wallpaper (mountain-side), so the
accent is now gold and the lock screen shows the same wallpaper as hyprpaper (it
showed kaiju before).

## 2026-12-17 — decisions

**What happened:** Alex asked for a customization hub; asked and answered: only
`accent` follows, waypaper as the picker, matugen for the colours. Alex installed
both (matugen 4.2.0, waypaper 2.9).

**Why / decision:** Agent decisions, Alex to confirm:
- Accent = tone 60 of matugen's primary palette: the designed accent's lightness, so
  white on toggles and chips keeps its contrast whatever the wallpaper.
- `--prefer saturation` picks the most saturated candidate; `--fallback-color
  #6d9863` for images without one.
- "Your own colour" is used exactly as given, not passed through matugen (that would
  turn `#6d9863` into `#5fa055`).
- The lock screen's wallpaper follows the pick too (it was a fixed path that had
  already drifted from hyprpaper's).
- Config holds the picked values (user settings) so Theme still reads only Config
  (§4.3.3).
- matugen's config is generated per run in a temp dir (paths from the repo), so nothing
  is needed in `~/.config/matugen`.
