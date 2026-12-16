# #13 — feat(services): brightness and night mode

Issue: https://github.com/alexander-friberg/satsuma/issues/13
Branch: `feat/13-brightness-night-mode`

## Goal

`shell/services/Brightness.qml`: a data-only singleton for screen brightness (get /
set, live on outside changes, hidden without a backlight) and night mode (on/off,
warmth 0–1) that survives a shell reload.

## References

- Design doc sections: §3.3 (quick settings: brightness click toggles night mode,
  scroll ±5%), §4.3.3, §4.3.4 (user settings in config)
- Mockup files: `cards.md` → Brightness (slider; night-mode switch; warmth slider
  only while night mode is on)
- Tokens used: none (data only)
- Mockups to compare (for `visual-check`): none (the card is #26)

## Backend choice

- **Brightness: brightnessctl** (installed): `brightnessctl -m -c backlight` to read,
  `set N%` to write. Exits 1 without a backlight → `present` false.
  Live updates: `udevadm monitor --udev --subsystem-match=backlight` prints a line on
  every backlight change (keys, brightnessctl, other tools); each line re-reads.
  Event-driven, no polling.
- **Night mode: hyprsunset** (installed, v0.4.0, already started by Alex's
  autostart): `hyprctl hyprsunset temperature <K>` for on, `hyprctl hyprsunset
  identity` for off. hyprsunset can't report identity mode, so the on/off state and
  warmth live in Quickshell `PersistentProperties` (they survive reloads). On first
  start the shell doesn't touch hyprsunset.

## Approach

1. `shell/config/Config.qml`: `nightCoolest` 6000 K (warmth 0%), `nightWarmest`
   2500 K (warmth 100%), `brightnessMin` 0.05.
2. `shell/services/Brightness.qml`: `present`, `level` 0–1, `setLevel(v)` (clamped
   to `brightnessMin`–1; shown at once, confirmed by the udev event); `nightMode`,
   `warmth`, `setNightMode`, `toggleNightMode`, `setWarmth` (re-applies while on);
   pure `parse(line)` and `kelvin(w)` for tests.
   Scroll steps (±`scrollStep`) are the module's job.
3. Tests (scratchpad, live, restored afterwards): parsing; an outside `brightnessctl
   set 95%` showing up; `setLevel(0.9)` read back; night mode on at warmth 0.7 →
   hyprsunset 3550 K; shell reload → state kept; off; restore Alex's 6000 K and
   100%.

## New dependencies

None installed. `docs/dependencies.md`: brightnessctl and hyprsunset (the
night-mode backend chosen here) are now "in use"; udevadm is part of systemd.

## Edge cases to test

- No backlight (desktop monitors): `parse` of empty / non-backlight output → null,
  `present` false, setLevel does nothing.
- Brightness 0 requested: clamped to `brightnessMin` (the panel never goes black).
- Warmth changed while off: stored, applied when night mode turns on.
- Monitor scale ≠ 1, battery, network: N/A.

## Open questions

None blocking. Agent decisions (Alex's standing instruction, 2026-12-16):
1. Backends: brightnessctl + udev events; hyprsunset via `hyprctl hyprsunset`.
2. Warmth 0–100% maps linearly to 6000–2500 K, default warmth 50%, as Config
   settings.
3. `brightnessMin` 5%.
4. First start leaves hyprsunset alone (whatever Alex's autostart set).

Note for Alex (his live config, not changed here): `~/.config/hypr/autostart.lua`
runs `hyprsunset && sleep 1 && hyprctl hyprsunset identity`. The `&&` makes the
identity call wait for hyprsunset to exit, so it never runs and the screen stays at
hyprsunset's default 6000 K. `hyprsunset & sleep 1 && hyprctl hyprsunset identity`,
or `hyprsunset -i` if the installed version supports it, would start neutral.
