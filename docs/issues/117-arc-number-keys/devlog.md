# #117 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check and testing

Compared: the active state's arc region (`grim -g`) after the change loaded in the live
shell. It opens and closes as before; nothing visible changed. The settings icon is
dimmed (its app is the `""` placeholder), so key 5 does nothing for now.
Not tested: an actual key press. `wtype` isn't installed, and `ydotool` needs its root
daemon (`/dev/uinput`), which is a system change (S4/S5), so it isn't used. **Alex to
try:** open the active state, press 2 → a terminal opens and the overlay closes;
press 5 → nothing; open a card, press 1 → nothing.

## 2026-12-17 — request

**What happened:** Alex asked in chat for keys 1–5 to launch the arc apps while the
launcher is active.

**Why / decision:** Agent decisions, Alex to confirm: the keys behave exactly like a
click (launch + close); they're ignored while a card is open, so typing in a card
(e.g. the Wi-Fi password) can't launch apps; keypad digits count too.

**Follow-up:** none
