# #128 — devlog

Newest entry first.

---

## 2026-12-18 — visual check and tests

Live on 0.57.2: `getoption` shows the active border changing with each wallpaper and
the inactive one at `#909090`; the active window's own property has the colour; gaps
and rounding untouched; `configerrors` empty.
**Not seen on screen:** Alex's `windowrules.lua` (`no-border-wtv1`) hides the border of
a lone tiled window, and that was the only window there. Alex to check with two windows.
Config load with stubbed `hl.*`: missing, broken and malformed files give `#6d9863`.
Hook: a refused colour is logged as failed, the old border stays and the error list is
cleared; without Hyprland it is skipped.

## 2026-12-18 — decisions

**What happened:** Saving `hypr/satsuma.lua` made Hyprland reload by itself, so the new
inactive border is already live.

**Why / decision:** Agent decisions:
- **Runtime:** `hyprctl eval` with `hl.config` works on 0.57.2, so no reload is needed
  (the spec asks which way works).
- **`~/.config/hypr/hyprland.lua` is unchanged:** it already loads `satsuma.lua`, which
  reads the generated file.
- **The inactive border gets more visible:** `#909090` is opaque, the #100 hairline was
  white `.14`. The spec decides it.
- A test with a bad colour left an error in Hyprland's list for a moment; the next valid
  call cleared it, and the hook now does the same.
