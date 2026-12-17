# bar-inactive.png — inactive state (normal use)

![bar-inactive](bar-inactive.png)

The everyday state. Windows have the screen, and the shell keeps to a compact status
line, the workspace dots and a hint that the bar can be pulled up.

Values reference [tokens.md](tokens.md). Canvas 1920 × 1080.

> **Changed from the mockup:** the cream frame (`#ccc6a5`) is replaced by `outline`
> (`#909090`). See design doc rule 1.2.

---

## Window frame

- The large rounded rectangle is **not** a shell surface. It is the Hyprland border of
  the window(s):
  - `general.border_size` = `strokeFrame` 6
  - `decoration.rounding` = `radiusFrame` 56, shaped by `decoration.rounding_power` =
    `radiusFramePower` 4 (a boxier squircle, #85)
  - active and inactive border color = `outline`
- So the frame only exists when a window is open. An empty workspace shows the plain
  wallpaper.
- Mockup position: frame spans x 0–1893, y 97–995 (the mockup's window is slightly
  off-center to the left). Implementation: the dots and the compact status reserve
  their space with a layer-shell exclusive zone (62 each: `marginTop` + `dotSize`,
  `statusBottom` + small battery), and windows keep `gapsOut` 16 from it (#9, #59).

## Workspace dots (top center, same in both states)

- One dot per **occupied** workspace, plus the active one even when it's empty. Sorted
  by workspace number.
- `dotSize` 38, `dotPitch` 94, top at `marginTop` 24, the row centered on the monitor.
- Active `dotActive`, others `dotInactive`.
- Click: switch to that workspace. Scroll over the row: previous/next workspace.
- When a dot appears or disappears it scales 0 ↔ 1 (`durFast`, `easeEnter` /
  `easeExit`) and the row re-centers with `durNormal`.
- Shown on **every monitor**, each with its own workspaces.

## Compact status (bottom-left)

| Element | Size | Notes |
|---|---|---|
| Clock | `fontClockSmall` 36, x = `marginX` | `HH:mm` |
| Battery | `batterySmall` 68 × 28 | Hidden without a battery; `battery-charging` while charging; `batteryLow` color under 15%. |
| Wi-Fi | `iconBar` | Signal level; shown crossed out when disconnected. |

Baseline about 30 px above the screen bottom, items spaced 24 apart.

## Pull-up hint (bottom center)

- **Arc peek**: the top of the launcher arc showing above the screen edge, visible
  width `arcPeekWidth` 416, `stroke` 5, `outlineInBar`. It is the same arc as in
  the active state, lowered.
- **Chevron**: `Chevron.qml` pointing up, about 34 × 16, centered about 12 px above
  the arc apex.
- Opening the active state:
  - **click** the chevron or arc peek (always on)
  - **hover the bottom screen edge** (optional, setting `revealOnEdgeHover`,
    default off). When on, a short delay (about 150 ms) avoids opening by accident.
- Hover over the chevron: it lifts 4 px, `durFast`, `easeEnter`.

## Other monitors

Monitors other than the primary show workspace dots and compact status only: no arc
peek and no active state.
