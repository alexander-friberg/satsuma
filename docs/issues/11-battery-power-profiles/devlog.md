# #11 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-16 — implementation and tests

**What happened:** Built `services/Battery.qml`. API from the installed Quickshell
0.3.2 qmltypes (plan.md). UPower data loads asynchronously, about 1 s after the
singleton is first touched; bindings pick it up when it arrives.
Live test against `upower -i` (BAT0, discharging): level 0.350 (35%), charging
false, time to empty 7981 s (upower "2.2 hours"), health 0.7702 (77.02%),
capacity 39.28 Wh, design 51.00 Wh (upower `energy-full-design` 51 Wh), cycles 628
(upower `charge-cycles` 628). Profiles power-saver, balanced, performance; current
balanced.
No battery: `findBattery([])`, AC only, and an absent battery → null; with no
device, every property falls back (present false, numbers 0, health and cycles −1).
`setProfile("bogus")` is ignored.

**Profile switch:** `setProfile("performance")` showed "performance" at once, then
the service followed the daemon straight back to "balanced". `powerprofilesctl
set performance` / `power-saver` and a raw `busctl set-property` behave the same
way: exit 0, profile stays balanced, no holds (`list-holds` empty), nothing in the
daemon's journal, no tlp/tuned/auto-cpufreq. So the daemon doesn't take the
change for any client on this machine. The likely cause is the agent's command
sandbox filtering system D-Bus writes. Reads work, and the service follows
whatever the daemon reports immediately, including the bounce back. **needs Alex:**
run `powerprofilesctl set performance && powerprofilesctl get` in his own terminal
(then `powerprofilesctl set balanced`). If it stays balanced there too, it's a
system issue for the Battery card (#30).
`qmllint`: only the singleton exception. The UPower module's type info doesn't
declare its dependency on Quickshell core, so `UPower.devices.values` gave a false
"values not found"; the model is read through a `var` property instead.

**Why / decision:** Agent decisions in plan.md "Open questions" (one battery, low
while charging, cycles 0 = not reported).

**Follow-up:** #30 (Battery card; profile switching to confirm on Alex's machine)

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
