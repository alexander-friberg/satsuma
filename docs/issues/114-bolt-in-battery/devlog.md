# #114 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live region captures (`grim -g`, logical coordinates) of the status row and
the active battery pill, charging at 82%. Not committed (they're small; described
here). No mockup shows a charging glyph.
First try, bolt 13 at stroke 2: the dark bolt ran over the outline at the top and
bottom and read as a break in the battery. **Fixed:** bolt 10, Lucide stroke 1. The
outline stays whole and a clear dark zig-zag sits in the fill. A one-pixel dark
notch is left where the tip meets the bottom outline (anti-aliasing). At real size it
reads as a charging battery. The active pill shows the same glyph.
Not captured: the battery card. `toggleCard battery` doesn't open it, because cards by
key only know quick settings and power. Its bolt follows the same rule (13 on the
16 px body; the drawn bolt, 20/24 of the size, fits inside the outline).

## 2026-12-17 — decisions

**What happened:** Alex chose "inside the battery" (in chat, #114).

**Why / decision:** Agent decisions, Alex to confirm:
- The bolt is part of `BatteryIcon`, so the inactive status, the active battery pill
  (which had no bolt) and the battery card (which had one beside the glyph) all show
  it the same way.
- Two tones, split at the fill's edge (`onFill` on the fill, `textPrimary` beside it),
  so the bolt shows at any charge.
- A solid bolt (new `Icon.filled`), because at 10 px an outlined bolt is a blur.
- Sizes `batteryBarBolt` 10, `batteryCardBolt` 13, `batteryBoltStroke` 1, by eye
  (tokens.md).

**Follow-up:** none
