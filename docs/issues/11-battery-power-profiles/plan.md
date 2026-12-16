# #11 — feat(services): battery and power profiles

Issue: https://github.com/alexander-friberg/satsuma/issues/11
Branch: `feat/11-battery-power-profiles`

## Goal

`shell/services/Battery.qml`: a data-only singleton with battery presence, level,
charging, time to empty/full, low state, health (capacities in Wh, charge cycles
when reported) and power profiles (list, current, set), and a clean no-battery case.

## References

- Design doc sections: §3.3 (battery: hidden without one, charging state,
  `batteryLow` under 15%, click opens the Battery card), §4.3.3 (no visuals in
  services)
- Mockup files: `cards.md` → Battery card (charge, health, capacity, cycles hidden
  when not reported, power profile tiles)
- Tokens used: none (data only)
- Mockups to compare (for `visual-check`): none (the card is #30)

## API checked against the installed Quickshell 0.3.2

`quickshell-service-upower.qmltypes`: `UPower.devices` / `displayDevice` /
`onBattery`; `UPowerDevice` `isLaptopBattery`, `isPresent`, `percentage` (0–1),
`state` (`UPowerDeviceState`), `timeToEmpty` / `timeToFull` (s), `energyCapacity`
(Wh), `healthPercentage` (0–100), `healthSupported`, `nativePath`;
`PowerProfiles.profile` (writable), `hasPerformanceProfile`; `PowerProfile` enum.
Not in the type: design capacity (= `energyCapacity` ÷ health) and charge cycles
(read from `/sys/class/power_supply/<nativePath>/cycle_count`).

## Approach

1. `shell/services/Battery.qml` (singleton; imports Quickshell, Quickshell.Io,
   Quickshell.Services.UPower):
   - `device`: the first present laptop battery (`findBattery(devices)`, pure, so
     the no-battery case can be tested with plain objects). `present`.
   - `level` 0–1, `charging` (Charging / PendingCharge), `full`, `low` (< 0.15,
     §3.3), `timeToEmpty` / `timeToFull`.
   - `health` 0–1 (−1 unsupported), `capacity` and `designCapacity` in Wh,
     `cycles` (−1 when not reported; sysfs 0 counts as not reported). sysfs doesn't
     notify changes, so the cycle file is re-read when the level changes.
   - `profiles` (ppd names; "performance" only when the hardware has it), `profile`,
     `setProfile(name)` (ignores unknown names).
2. Tests (scratchpad, live): values against `upower -i`, the no-battery cases with
   fake devices, a profile switch read back from `powerprofilesctl get` and the
   service, then restored to balanced.

## New dependencies

None. upower and power-profiles-daemon were already installed and running; moved
from "planned" to "in use" in `docs/dependencies.md`.

## Edge cases to test

- No battery: `findBattery` on [], AC-only, absent battery → null, `present` false,
  nothing errors (numbers 0, `cycles` −1, `health` −1).
- No performance profile: `profiles` has two entries.
- Unknown profile name: ignored.
- Monitors, network, notifications: N/A.

## Open questions

None blocking. Agent decisions (Alex's standing instruction, 2026-12-16):
1. One battery: the first present laptop battery. Machines with two batteries show
   the first (UPower's display device would combine them, but it has no health).
2. "Low" is below 15% whether or not it's charging (cards.md: "under 15%, segments
   use `batteryLow`").
3. A charge-cycle count of 0 in sysfs is treated as "not reported" (hidden), as many
   drivers report 0 without a counter.
