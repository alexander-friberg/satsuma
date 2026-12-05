# #3 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — reviewer: easing ran backwards after the first hover (fixed)

**What happened:** reviewer (CHANGES REQUIRED) found that
`Behavior { easing.type: hovered ? easeEnter : easeExit }` starts the animation
before the easing binding updates, so after the first transition every direction
used the other direction's curve (grow = OutCubic, shrink = OutBack). Affected: Pill
press, Pill hover, IconButton hover, Chevron lift.

**Why / decision:** replaced with a `State` plus one `Transition` per direction
(`to:` = easeEnter/easeExit as specified, `from:` = the other). Verified on the real
component files under `qs` (scratchpad harness sets each component's state,
alternating 4×, and checks for overshoot): hover/lift in = OutBack, out = OutCubic;
press in = OutCubic, release = OutBack, every phase. Chevron rotation keeps its
Behavior (always easeEnter, so not affected).

**Follow-up:** later components with direction-dependent motion should use the same
pattern.

## 2026-12-05 — visual check
Compared: `screenshots/components-default.png` (Alex's env) and
`screenshots/components-default-qtscale1.png` (`QT_SCALE_FACTOR` unset) vs
`docs/design/components.png`. Preview: a throwaway layer-shell panel
(`satsuma-preview`, top-right corner, scratchpad config symlinking `shell/`), captured
by region only. Monitor: eDP-1 1920×1080, Hyprland scale 1.6.
Matches: one outline color (`outline`; `outlineInBar` over the scrim), 5 px strokes,
pills fully round, compact pills round with `radiusCard` too, glyphs (menu, square,
minus, x) and chevron drawn in `outline` at 5 px with round caps, disabled content at
40% with the outline unchanged, text/icons in `text`.
Differences:
- Pill text sat at the top of the pill (hidden icon counted in the content box):
  **fixed**, every content item is centered in the pill.
- Glyphs 32 and chevron 34 × 16 vs ≈ 60 and ≈ 70 × 38 on the sheet: **intentional**
  (`iconCard`, `chevronWidth/Height`; the sheet is drawn larger, Alex Q2/Q3).
- **Needs Alex: overall size.** Alex's Hyprland env (`~/.config/hypr/env.lua`) sets
  `QT_SCALE_FACTOR=1.20`, which Quickshell inherits. On top of the monitor scale 1.6,
  the shell draws 1.6 × 1.2 = 1.92× the token px (wide pill ≈ 505 physical px instead
  of ≈ 420). With `QT_SCALE_FACTOR` unset, sizes match the tokens × monitor scale.
  Question: launch the shell without `QT_SCALE_FACTOR`, or keep it?
  **Answered by Alex: launch without it.** Recorded in design doc §1.5 and the
  `quickshell-qml` skill's run command; noted on #32 (switch-over, which owns the
  real launch). `components-default-qtscale1.png` shows the intended size.
- Hover, press, chevron flip/lift: can't be judged from stills and the cursor can't be
  moved without `hyprctl dispatch`. Durations/easings come only from Theme (checked
  in code review); Alex to try interactively.

## 2026-12-05 — implementation notes

**What happened:**
- `Icon.qml` reads the SVG with `FileView` (Quickshell.Io), replaces `currentColor`
  and `stroke-width`, and shows it as a data-URL `Image` with `sourceSize` = icon size
  (crisp at scale 1.6). Colors with alpha (`outlineInBar`) are tinted opaque and the
  alpha goes on the image's opacity, because SVG reads `#AARRGGBB` differently.
- Added `Theme.lucideStroke(px, size)` (`px * 24 / size`): the formula from the
  `iconStroke` note in tokens.md, kept in Theme so the 24-unit viewBox number lives
  in one place. Not a new value.
- Chevron is one `ShapePath` (two lines, round caps and join), inset by half the
  stroke so caps stay inside 34 × 16.
- `color: "transparent"` in Pill and the Chevron path: "no fill" (components.md:
  "fill transparent"), not a design color.

**Follow-up:** none

## 2026-12-05 — Alex: Q5, Q6; tokens added

**What happened:** Alex answered Q5 (`chevronHoverLift` 4) and Q6 (`iconRow` 28 in
compact pills).

**Why / decision:** added to tokens.md: `chevronWidth` 34, `chevronHeight` 16,
`chevronHoverLift` 4 (Component sizes); new "States" table with `scaleHover` 1.06,
`scalePress` 0.96, `scaleHoverGlyph` 1.1, `opacityDisabled` 0.4; `iconStroke` note for
the 5 px glyph exception; `iconRow` note for compact pills. Mirrored in Theme.qml.
components.md updated to match. The Lucide `chevron-up`/`chevron-down` files stay
listed (Alex didn't ask to remove them).

**Follow-up:** none

## 2026-12-05 — plan review, Alex's answers, doc mismatch reported

**What happened:** first plan review: CHANGES REQUIRED. Missing from the plan:
`outlineInBar` for elements over the scrim, chevron hover (4 px, no token), icon size
in a compact pill, and Chevron (Shapes) vs Lucide `chevron-*` consistency with Q3.
Alex answered Q1, Q2, Q4 yes and Q3 (b) at the same time.

**Mismatch reported (design doc: tokens.md wins on values):** tokens.md implies
hamburger/window-control glyphs are Lucide at `iconCard` 32 with `iconStroke` 2
(≈ 2.7 px); components.md and the sheet show `stroke` 5. Alex chose 5 px: glyphs
render at `Theme.stroke`. Recorded in components.md in this issue's docs commit.

**Why / decision:** plan updated (onScrim, Chevron drawn as two 5 px strokes, compact
icon and chevron lift asked as Q5/Q6).

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
