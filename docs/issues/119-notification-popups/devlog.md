# #119 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — reviewer: text vanished before the collapse

**What happened:** The reviewer found (CHANGES REQUIRED) that a tile read its text
from the center's row (`Notifications.find`), so when the center let go first (×,
"Clear all", the app closing it) the text and the height dropped before the
collapse. **Fixed:** the popup row copies glyph, app name, line, time and critical at
arrival; the tile reads only those. Notes taken too: the age comes from a
`SystemClock` (a critical popup no longer says "now" forever), and a tile pushed off
the stack is marked `leaving` and collapses instead of vanishing (rows marked
leaving don't count toward the 3).
Retested live: flood of 5 → 3 shown, newest on top; `notify-send -p` then
`CloseNotification` over D-Bus (an app closing its own notification) → the popup
goes. The 150 ms collapse itself is too short to capture.

---

## 2026-12-17 — visual check and testing

Compared: region captures (`grim -g`, top-right corner only) in the live shell after
`notify-send` test notifications. No mockup; checked against notification-popup.md
and the v2 tile.
Matches: one glass tile with the app chip, app name (600), "now", and the body in
`textSecondary`, 2 lines then an ellipsis. 32 px from the right edge, top just under
the dots' strip.
- Flood of 5: exactly 3 shown, newest (5) on top, 6 apart.
- All gone after 5 s.
- `-u critical`: still shown after 6.5 s.
Not seen: blur behind it. Hyprland needs a reload for the new `popup` namespace in the
glass rule; until then it's the plain `glassFill` .72. A click (opens the card) and the
× need a pointer: Alex to try. Test notifications were left in Alex's center, and the
critical popup on screen for Alex to close.

## 2026-12-17 — decisions

**What happened:** Alex asked for "some sort of notification popup". Asked and
answered: top-right; one tile on glass (exception to §3.4); 5 s, up to 3 stacked,
click opens the card, × dismisses, critical stays.

**Why / decision:** Agent decisions, Alex to confirm:
- Glass tile = `glassFill` + hairline + `radiusCard` (a free-standing surface like a
  card), `cardWidth` wide; no shadow, because the tile clips while it animates.
- Position: right `marginX`, top `reservedTop` (just under the dots' strip). No new
  tokens.
- Timeout and stack size are Config settings (`notificationPopupTimeout`,
  `notificationPopupMax`), next to `notificationLimit`.
- Quiet while the active state, a card or the lock is up; opening the active state
  clears the stack.
- Hover restarts the 5 s when the pointer leaves (pause = full time again).
- Side fix: `toggleCard battery` / `notifications` now place their cards (anchorOf
  only knew power and quick settings).
