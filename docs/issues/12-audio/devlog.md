# #12 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — implementation and tests

**What happened:** Built `services/Audio.qml`. Live test (Alex's output muted, so
silent): sink 57 "Built-in Audio Analog Stereo", volume 1.00, muted, matching
`wpctl status`. Outputs `[{57, "Built-in Audio Analog Stereo", active}]`. Fake nodes:
streams and sources dropped, labels fall back description → nickname → name, the
active flag follows the id. External `wpctl set-volume … 0.8` showed up at once
(service changes 1.00 → 0.80, the issue's acceptance criterion). `setVolume(0.9)`
→ `wpctl` 0.90; `setVolume(1.7)` → 1.00 (clamped); `setOutput` with the current
id and an unknown id → no change. Volume restored to 1.00, still muted.
Pipewire data arrives asynchronously after first use (`ready` false at startup).
qmllint: only the singleton exception (`Pipewire.nodes` read through a `var`, as
in Battery.qml).

**Why / decision:** Agent decisions in plan.md "Open questions" (0–1 scale; mute
not toggled live; one output on this machine).

**Follow-up:** #25 (Volume card), #22 (quick-settings pill: mute click, ±5% scroll)

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
