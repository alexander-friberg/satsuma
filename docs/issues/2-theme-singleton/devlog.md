# #2 — devlog

Record anything out of the ordinary: misunderstandings, deviations from the plan or
mockup, new dependencies (and why), decisions Alex made along the way, reviewer
findings that were deferred.

Newest entry first.

---

## 2026-12-05 — Theme.qml built and verified

**What happened:**
- Token coverage (scripted): all 73 first-column tokens in tokens.md have a Theme
  member with the same name, and every single-value token has the same value.
- Not mirrored as properties, on purpose:
  - `reducedMotion`: a user setting, lives in `Config` (Theme reads it).
  - The "Hyprland equivalents" table: values for the Lua config, not QML.
- Rows that are not one QML value:
  - `radiusPill` / `radiusSwitch` → functions `radiusPill(height)` /
    `radiusSwitch(size)` (Alex).
  - `batteryLarge` 124 × 58 → `batteryLargeWidth` / `batteryLargeHeight`;
    `batterySmall` 68 × 28 → `batterySmallWidth` / `batterySmallHeight`.
  - `fontBadge` "16, bold" → `fontBadge: 16` + `fontBadgeWeight: Font.Bold`;
    `fontWeight` Regular → `Font.Normal`.
  - `iconSet` (Lucide) → `iconDir` + `icon(name)`. Uses
    `Quickshell.shellPath("assets/icons")` because Quickshell runs the QML from a
    symlinked build dir, so a path resolved relative to Theme.qml would point there.
    Checked: `Theme.icon("wifi")` → `.../satsuma/shell/assets/icons/wifi.svg`, exists.
- reducedMotion: set `true` in Config → `durFast`, `durNormal`, `durMax`, `stagger`
  logged `0 0 0 0`; back to `false` → `150 250 350 30`. Config reverted.
- qmllint (Qt 6, command in #1 devlog): `shell.qml` clean; `Config.qml` and
  `Theme.qml` only the §2.5 singleton exception.

**Why / decision:** naming splits follow tokens.md names with a suffix so they're
greppable from the token name.

**Follow-up:** none

## 2026-12-05 — Alex's answers to the plan questions

**What happened:** asked on the issue (S1) before implementing.

**Why / decision:**
- Theme may import `qs.config` (only Config, for `reducedMotion`). Recorded in
  design doc §4.3.3 and the `quickshell-qml` skill's import table.
- `radiusPill` / `radiusSwitch` become Theme functions
  (`radiusPill(height)`, `radiusSwitch(size)`).
- `stagger` → 0 under `reducedMotion`: not asked, tokens.md already says every
  duration in the Motion table is treated as 0 (reviewer pointed this out).
- Alex asked for a follow-up issue for the Qt 5 `qmllint` problem from #1: added
  `docs/backlog/33-qmllint-qt6.md` and created it with `scripts/create-issues.sh`.

**Follow-up:** #34

<!-- visual-check entries use:
## YYYY-MM-DD — visual check
Compared: <screenshots> vs <mockup>
Matches: …
Differences: <each: fixed / intentional (why) / needs Alex>
-->
