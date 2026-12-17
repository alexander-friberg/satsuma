# #96 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — reviewer: separator component

**What happened:** The first review failed: the battery and sound cards drew the
separator rule as a module-level Rectangle (design doc §4.3: only base components
draw), and the same rule was in five places.
**Decision:** New `shell/components/Separator.qml` (`strokeDivider`, `separator`,
`gapAbove` / `gapBelow`), used by Card, RowList, VolumeCard and BatteryCard.
Re-checked live: battery and power cards unchanged.

## 2026-12-17 — visual check

Compared: live screenshots of all seven cards opened by IPC (notifications, sound,
display, Wi-Fi, Bluetooth, power, battery; over the active bar, not committed) vs
v2/cards.png.
Matches: titles and trailing items ("Clear all", "89%"), toggles before the `x`,
section labels and separators, chip rows (green connected chip), check on the
active output, the warmth slider greyed out with the hint, Power's two groups with
the cursor on Lock, the battery glyph with one fill bar, health meter, segmented
power mode. Spacing within ~2 px of the profiles measured on the mockup.
Not checked live:
- The notifications empty state (Alex had notifications; clearing them would
  throw away his own).
- The Wi-Fi password field (no IPC route to it; it needs a click on a secured
  network on Alex's session).
Intended differences: the close `x` in every title row (Alex, Q1); the mockups
draw none.

## 2026-12-17 — decisions

**What happened:** Built the v2 bodies on the #95 components.

**Why / decision (agent decisions):**
- Wi-Fi with nothing connected: the list is headed `NETWORKS` (an `OTHER NETWORKS`
  under no known network would read oddly). Statuses kept: "connecting…" and
  "saved" (the mockup shows neither, but they say what a click will do);
  "connected" dropped (the green chip says it). Lock on every secured network, as
  the spec says (v1: only unsaved ones).
- Bluetooth: "paired" dropped (mockup); "connected" kept.
- Battery: a bolt (`zap`, `textSecondary`) between glyph and time while charging;
  the mockup shows the discharging case only. Glyph measured 32 × 16, stroke 1,
  inset 2, nub 2 × 6 at gap 2; the new `BatteryIcon.qml` takes those as defaults and
  #97 can set the bar's.
- Card placement keeps clamping to `marginX` (56 today), the margin the pills use,
  so a clamped card still lines up with the power pill as in
  context-volume-card.png; #98 moves `marginX` to v2's 32.
- "The opening quick-settings segment shows its pressed fill" (issue goal) is left
  to #98: the v2 segments don't exist until the active bar is redrawn; v1's
  pressed ring keeps marking the opener.
- Spacing tokens from mockup profiles: item gap 8 (measured 8–10), section
  separator 12 either side (12–14), label → rows 4 (4–6), line gap 6 (6–8).

**Follow-up:** #97 (bar battery uses BatteryIcon), #98 (pressed segment, marginX 32)
