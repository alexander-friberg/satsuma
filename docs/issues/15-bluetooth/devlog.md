# #15 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — implementation and tests

**What happened:** Built `services/BluetoothState.qml`. Live test, read-only (no
device names recorded): adapter available and on; two paired devices of kind
"headphones", not connected, matching `bluetoothctl` (two paired, icon
`audio-headset`, not connected). Kind mapping: audio-headset / audio-headphones →
headphones, audio-card → speaker, input-keyboard → keyboard, input-mouse → mouse,
input-gaming → other (first version mapped every `input-*` to mouse; narrowed),
phone, computer, empty / camera → other. Fake list: unpaired device dropped,
connected first, then by name, a nameless device shown by address. `toggle` with an
unknown address did nothing.
qmllint: only the singleton exception (`Bluetooth` read through a `var`: the
module's type info hides `BluetoothAdapter` from qmllint).

**Why / decision:** Agent decisions in plan.md "Open questions".

**Follow-up:** #28 (Bluetooth card: glyph per kind), #22 (quick-settings toggle)

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
