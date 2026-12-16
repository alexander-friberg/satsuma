# #7 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — reviewer findings fixed

**What happened:** The first component review failed on two points:
1. SelectOutline's states were named after the input, not after the visible level.
   For a row in a RowList (`showSelected: false`) "selected" meant opacity 0, so a
   hovered row that got clicked faded out with OutBack, and a row the selection
   left under the pointer faded in with OutCubic.
2. ListRow's MouseArea sat above the trailing slot, so a trailing compact switch
   never got its clicks.

**Why / decision:**
1. The states now name the level: "selected" only when it is drawn, "hovered" only
   when not selected, otherwise "". Harness with `showSelected: false`: hover 0.5
   (peak 0.526), click → 0 with max 0.5 (fade out, no overshoot), selection leaves
   the hovered row → 0.5 with peak 0.526 (fade in). Outside a list nothing changed
   (full harness rerun, same values as below).
2. The MouseArea is now the face's first child, below the content: at the trailing
   switch the topmost face child is the content, so the Switch's own MouseArea
   takes the click. Clicks elsewhere pass through the content to the row.

The note that RowList needs focus for keys is now in its header comment.

**Follow-up:** none

## 2026-12-16 — visual check
Compared: screenshots/rows-tiles-default.png (scratchpad `satsuma-preview` layer
window, region capture, monitor scale 1.6) vs cards.png (Power, Wi-Fi, Battery
power profile) and components-extended.png (List row).
Matches (logical px): rows 364 × 64, outer edge 20 from the card edge on both
sides; Lock icon centre 38.5 from the row edge (cards.png 38.5); one selected
outline per list on the first row; status right-aligned in `textMuted`; selected
tile 116 × 88, tiles 8 apart, running to 20 from the card edge; outline `#909090`,
5 px, radius 20 everywhere.
Differences:
- Hover (50% outline) isn't in the capture. I can't move Alex's pointer, so it's
  covered by the harness values instead (**intentional**).
- Wi-Fi lock: cards.png draws it about 21 px (glyph 16 × 18); here it is `iconRow`
  28, because no token covers the smaller size. It is `textMuted`, as in the mockup.
  **needs Alex**
- All Wi-Fi rows use the full `wifi` glyph; signal-strength glyphs are the Wi-Fi
  card's job (#27) (**intentional**).

## 2026-12-16 — implementation and tests

**What happened:** Built SelectOutline (shared outline states), ListRow, RowList and
ProfileTile. Headless harness on the real files (scratchpad, Timers):
- SelectOutline opacity: none → hovered 0.5 (OutBack peaks at 0.526), hovered →
  selected 1, selected → hovered 0.5 (fade-out only, min 0.5), hovered → none 0,
  none ↔ selected 1 / 0, selected with `showSelected: false` stays 0.
- RowList: 5 rows → height 336 (5 × 64 + 4 × 4); highlight 364 wide at x −12 in a
  card; currentIndex −1 → 0 appears in place (y 0, no slide from the top); moveDown
  slides 0 → 68 and overshoots to 71.55 (OutBack); 6 × down clamps at 4 (y 272);
  9 × up clamps at 0; activate + select(3) → 2 activations, last 3; model shrinks
  to 2 → index 1, y 68; index −1 → outline fades to 0.
- Empty list: count 0, height 0, ↑/↓/Enter do nothing, outline hidden.
- ListRow 340 × 64 by default; ProfileTile 116 × 88; click() emits clicked.
- reducedMotion (copied config): durFast 0, hover opacity jumps to 0.5, the
  highlight jumps to y 136.
qmllint (Qt 6) clean on all four files (RowList needed `pragma ComponentBehavior:
Bound` for the delegate's ids).

**Why / decision:** SelectOutline isn't in the plan's first version. Rows, the list
outline and tiles share the same states, so it is one component rather than three
copies.

**Follow-up:** #27 (lock size, signal glyphs), #30 (tile grid in the Battery card)

## 2026-12-16 — Alex's answers, tokens

**What happened:** Alex answered in the Claude Code chat on 2026-12-16 (quoted on the
issue by the agent): yes to all six tokens, (a) one
sliding selection outline per list, the same 50% hover on tiles, and launcher row
sizes left to #31. Added `rowPadding`, `rowGap`, `rowSpacing`, `rowCardInset`,
`tileGap` and `opacityHover` to tokens.md and Theme.qml, and updated
components-extended.md (List row, Profile tile).

**Why / decision:** Plan and tokens go into one commit through one review, to
save reviewer tokens. This was the agent's proposal, and Alex approved it in the same chat
answer (the reviewer change itself is #40).

**Follow-up:** #31 (launcher row label 20 / icon ≈ 32)

## 2026-12-16 — plan and questions

**What happened:** Measured cards.png, components-extended.png and
context-launcher.png per pixel (numbers in plan.md). Six tokens are missing, and the
selection model, tile hover and launcher row size are open. Asked on the issue.

**Why / decision:** The plan isn't committed yet. It will change with the answers,
so it goes through the reviewer once, after them (this saves a review run).

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
