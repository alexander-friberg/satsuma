# #13 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — implementation and tests

**What happened:** Built `services/Brightness.qml` and three Config settings.
Live test, with the state restored afterwards (brightness 100%, hyprsunset 6000 K):
- Read: present, level 1.00 (`brightnessctl` 100%). `parse` of a 50% line → 0.5;
  a non-backlight line and empty output → null (the no-backlight path).
- An outside `brightnessctl set 95%` showed up at once through the udev event
  (changes 1.00 → 0.95); back to 100%.
- `setLevel(0.9)` → `brightnessctl` 90% (21818 / 24242); back to 1.0 → 100%.
- `kelvin`: 0 → 6000, 0.5 → 4250, 1 → 2500.
- Night mode on at warmth 0.7 → `hyprctl hyprsunset temperature` 3550 (= kelvin(0.7)).
- `Quickshell.reload()` → after the reload nightMode true, warmth 0.7 (the
  acceptance criterion: same state after a reload).
- Off → `identity`. hyprsunset still reports the last temperature in identity
  mode, so "off" can't be read back, only seen. Then restored to 6000.
qmllint: only the singleton exception (Brightness.qml, Config.qml).
Found while testing: Alex's autostart never runs its `identity` call (plan.md).

**Why / decision:** Agent decisions in plan.md "Open questions".

**Follow-up:** #26 (Brightness card), #22 (night-mode click, ±5% scroll)

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
