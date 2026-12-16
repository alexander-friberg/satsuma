# #8 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — visual check
Compared: screenshots/badge-search-notifications.png (scratchpad `satsuma-preview`
layer window, region capture, scale 1.6) vs components-extended.png (Badge, Search
field, Notification item) and cards.png (Notifications card).
Matches: badge 32 × 32 on a 147 × 76 pill, 10 above and 6 past its top-right
corner, ring cutting the outline, `9+` for 12; search field 512 × 76 full pill, icon
28 inside the stroke, typed text and the "Search apps" placeholder in `textMuted`;
notification items: glyph at the content edge, app name 16 after it, age right in
`textMuted` 14, body `textMuted` 15, 2 lines then "…"; rules 1 px `outline` over
the full content width; no x in the card until hover, x always shown on the sheet
variant.
Differences:
- Item pitch 81 vs ≈ 77.5 in cards.png: `notificationGap` 16 on the grid (agent
  decision, listed for Alex).
- The dismiss x is bolder than on the sheet: it uses the 5 px component-glyph
  stroke, like the card's title x (agent decision, listed for Alex).
- No caret in the capture: the preview window has no keyboard focus, so the field
  has no active focus (**intentional**; blink timing covered by the code and token).

## 2026-12-16 — implementation and tests

**What happened:** Built Badge, NotificationItem and SearchField, and gave
IconButton a `size` property (default `iconCard`) for the notification's dismiss x.
Headless harness on the real files:
- Badge at `host` corner: x = 50 + 147 + 6 − 32, y = 50 − 10. 0 → 3: scale peaks at
  1.052, settles at 1; 3 → 4: pop to 1.158 (OutBack past 1.15), back to 1; 12 →
  `9+` (width 35.2); → 0: shrinks with OutCubic and hides. **Fixed:** while
  shrinking, the label showed "0"; it now keeps the last count (`9+` throughout).
- NotificationItem: 81 tall with a 1-line body; enter() heights over time 0 → 20 →
  … → 85.2 (OutBack) → 81 within `durNormal`; a long body stops at 2 lines
  (`truncated` true, item 101); dismiss() twice → height 0, one `dismissed`; the
  last item has no rule.
- Flood (in the preview window, so the Column lays out): 25 items entering 40 ms
  apart → all 81 tall, none misplaced, column 2025.
- SearchField 576 × 76 by default, radius 38, `text` binding; caret steps at
  `caretBlink` 500 (0 under reducedMotion = steady).
- Not tested: real key presses (↑/↓/Enter/Esc). I can't send key events headless
  without taking Alex's keyboard focus with a layer window. The handlers are one-line
  signal emits; the launcher (#31) tests them end to end.
qmllint (Qt 6) clean on Badge, NotificationItem, SearchField and IconButton
(SearchField needs `pragma ComponentBehavior: Bound` for the cursor delegate).

**Why / decision:** NotificationItem's hover uses a HoverHandler (passive), so
moving onto the x doesn't count as leaving the item and make the x flicker.

**Follow-up:** #24 (ring colour over the bar), #31 (search keys end to end)

## 2026-12-16 — plan, measurements, agent decisions

**What happened:** Measured components-extended.png and cards.png per pixel
(numbers in plan.md). There are fourteen missing tokens, mostly values
components-extended.md already states in prose.

**Why / decision:** Alex's standing instruction (2026-12-16, chat, quoted on #8):
decide routine gaps and only ask if crucial. The agent decided the tokens and the
four choices in the plan's "Open questions", and lists them in the PR for Alex
to confirm. The plan and tokens go into one commit through one review.

**Follow-up:** #24 (badge ring over the bar's scrim: a colour or a mask)

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
