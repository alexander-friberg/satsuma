# #28 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-17 — visual check

Compared: live screenshot (not committed: device names) vs cards.png (Bluetooth),
opened through a temporary IPC hook (not committed).
Matches: master switch ON in the title row; Alex's two paired headphones as rows with
`headphones` and "paired"; row spacing as in the mockup.
Differences: no device was connected, so no row is selected (the mockup shows a
connected one selected; same RowList selection as the volume and Wi-Fi cards).
Not tested live: connecting, switching Bluetooth off (no pointer control; the calls
are the `BluetoothState` functions tested in #15).

## 2026-12-17 — built in one commit

**What happened:** Plan and code in one reviewed commit (fewer review runs); same
structure as the Wi-Fi card.

**Why / decision:** Agent decisions, Alex to confirm: kind → glyph (`smartphone`,
`laptop`, `bluetooth` for unknown; `mouse` and `laptop` added from Lucide 1.87.0); the
first connected device is the selected row; empty-state texts as in #27.

**Follow-up:** none

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
