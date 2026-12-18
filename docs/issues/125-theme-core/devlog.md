# #125 — devlog

Newest entry first.

---

## 2026-12-18 — review: two lost-request races

**What happened:** The reviewer reproduced two ways a wallpaper change could be lost:
a request arriving between reading and deleting the request file, and a `reapply`
cancelling an `apply` that was still reading the image.

**Why / decision:** The runner now claims the file with one rename, and only `apply`
and `color` count as newer. Any unexpected error is logged and a waiting request still
runs. The chip's icon now crossfades with the chip. All re-tested with injected
requests.

**Follow-up:** none

## 2026-12-18 — visual check and tests

Compared: the Wi-Fi card's toggle and active chip in the live shell (`grim -g`), no
mockup. Matches: accent and knob follow `apply` at once: mountain-side gold, beach
pink, chains (grey) the green fallback. The dark knob is readable on each.
Captures not committed (Alex's desktop and network names).

CLI, in a scratch cache: every command; unchanged wallpaper → no regeneration; lock and
unlock; bad colour refused; video and missing file leave the theme unchanged; five
quick `apply`s end on the last one with no processes left; a forced contrast failure
falls back; hooks that hang, crash or are missing don't stop the shell's. `reapply`
runs with matugen blocked. Contrast holds for every image in `~/wps`.
Not tested: picking in waypaper itself, and `reapply` at a real login (Alex).

## 2026-12-18 — files outside the repo

Approved in the spec ("Permissions"):
- `~/.config/waypaper/config.ini`: `post_command` (backup `config.ini.bak`)
- `~/.local/bin/satsuma-theme`: link to the script

`~/.config/hypr/autostart.lua` already runs `waypaper --restore --no-post-command`, so
login doesn't regenerate; unchanged.

## 2026-12-18 — decisions

**Why / decision:** Agent decisions:
- **Grey images:** matugen returns its own blue `#4285f4` (high chroma) for images with
  no usable colour, so a chroma check alone would pass them. `--fallback-color #6d9863`
  is given and that result counts as the fallback.
- **The fallback's accent is `#a4d397`**, not `#6d9863`: the spec asks for
  `matugen color hex "#6d9863"`, whose `primary` is lighter. The same goes for
  `color <hex>` (#121's `--accent` used the hex exactly).
- **`textOnAccent`** is new: white on tonal-spot accents is about 1.7:1. Not named
  `onAccent`, which QML reads as a signal handler for `accent`.
- **Source colour:** `--prefer saturation`, as in #121; matugen needs a choice when an
  image has several candidates.
- **Hooks run from the script, not matugen's `post_hook`**, so each gets a timeout and a
  log line, and `reapply` can run them without matugen.
- **Rendering from the extracted source colour** gives the same palette as rendering
  from the image (checked), so a large image is read only once.
- **Python instead of bash:** the HCT chroma and contrast maths. Checked against the
  published HCT values for red, green, blue, white and black.
- **`flock`** through Python's `fcntl`, the same kernel lock.
- **While locked** the lock screen also keeps the old wallpaper: `apply` does nothing.
