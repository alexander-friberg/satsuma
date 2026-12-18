---
name: visual-check
description: Screenshot the running Satsuma shell and compare it against the mockups in docs/design/. Use after any change that affects what's on screen, before staging for review.
---

# Visual check against the mockups

The reviewer reads code; this skill checks pixels. Run it for every issue that
changes anything visible.

## 1. Find the reference

- From the issue's `plan.md` (field "Mockups to compare"), pick the PNG(s) in
  `docs/design/` and read the matching `.md` for exact sizes and positions.
- Mockups are 1920×1080 design px, and one design px is one logical px (design doc
  §1.5, #113). Compare a capture against the mockup at `logical width / 1920`
  (`grim -g` takes logical coordinates; a 1920×1080 panel at scale 1.6 is 1200×675
  logical). The Hyprland window frame is the exception: physical px (#62).

## 2. Respect Alex's desktop (it is a live session)

- **Never capture the full screen while Alex's windows are visible.** Capture only the
  region of the component under test with a geometry (`grim -g`).
- If a full-screen capture is truly needed (e.g. the active-state overlay), switch to
  the **test workspace 9** first, and switch back after. Switching workspaces runs
  `hyprctl dispatch`, which asks Alex for permission; that's intended.
- Screenshots go to `docs/issues/<id>-<slug>/screenshots/`, named
  `<what>-<state>.png` (e.g. `volume-card-open.png`). Before committing one, view it
  and make sure nothing personal is in it; if unsure, don't commit it, describe it.

## 3. Capture

```sh
hyprctl monitors -j                  # monitor names, sizes, scale
grim -g "X,Y WxH" docs/issues/<id>-<slug>/screenshots/<name>.png
grim -o <monitor> docs/issues/<id>-<slug>/screenshots/<name>.png   # test workspace only
```

Capture every state the issue touches: default, hover (if you can trigger it),
open/closed, empty, error (e.g. Wi-Fi off), and the inactive/active state if relevant.

## 4. Compare

View the screenshot and the mockup (Read tool shows images). Check, in this order:

1. **Outline:** one color (`#909090`), 5 px. The window frame is 1 px: `accent` on the active
   window, `#909090` on the others (#128). No other outline
   colors.
2. **Rounding:** bar elements fully round; cards 20; inside cards 20; switches round;
   launcher search a full pill.
3. **Size and position:** against the `.md` numbers (±2 px at 1080p is fine).
4. **Color inside components:** only token colors; muted text `#a6a6a6`.
5. **Type:** JetBrains Mono Nerd Font at the token sizes; nothing clipped or wrapped
   unexpectedly.
6. **Spacing:** multiples of 8 for new gaps.

Animations can't be judged from a still: open/close the element a few times and note
anything that looks slow, linear or jumpy.

## 5. Report

Append to the devlog:

```md
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <list, each with "fixed" / "intentional (why)" / "needs Alex">
```

Fix differences you can fix, then re-check. Anything marked "needs Alex" is a stop
point: ask before going further.
