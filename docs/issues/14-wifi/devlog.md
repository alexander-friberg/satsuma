# #14 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — implementation and tests

**What happened:** Built `services/Wifi.qml`. Live test, read-only (network names
replaced by letters; nothing personal recorded): available, enabled, one
network listed (A, 0.77, secured, saved, connected), matching `nmcli` (enabled,
connected). With scanning on, 14 networks; off again afterwards. Without scanning,
NetworkManager only lists the connected network, so the card must call
`setScanning(true)` while it is open. `connectTo` on an unsaved secured network and on a
missing name → false, nothing happened (still connected). No hardware: `wifiDevice([])`
and wired-only → null. Fake list sorted `home+, saved+, strong+, owe-,
weak-open-` (hidden dropped; OWE and Open not secured).
qmllint: only the singleton exception (`Networking.devices` through a `var`, as in
Battery.qml).

**Why / decision:** Agent decisions in plan.md "Open questions" (what counts as
secured, sort order, password prompt out of scope, radio / connect not exercised
live).

**Follow-up:** #27 (Wi-Fi card: scanning while open, signal glyphs, lock size)

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
