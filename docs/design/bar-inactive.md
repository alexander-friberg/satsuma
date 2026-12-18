# bar-inactive.png — inactive state (normal use)

![bar-inactive](bar-inactive.png)

The everyday state. Windows have the screen, and the shell keeps to a compact status
line, the workspace dots and a hint that the bar can be pulled up.

Values reference [tokens.md](tokens.md). Canvas 1920 × 1080.

> **Changed from the mockup:** the cream frame (`#ccc6a5`) is replaced by `outline`
> (`#909090`). See design doc rule 1.2.

> **v2 (#97).** The dots, the compact status and the pull-up hint below follow
> [v2/bar-inactive.png](v2/bar-inactive.png) and the [v2 spec §3](v2/README.md).
> The window frame is still v1 until #100.

---

## Window frame

- The large rounded rectangle is **not** a shell surface. It is the Hyprland border of
  the window(s):
  - `general.border_size` = `strokeFrame` 1 (a hairline since #100; was 6)
  - `decoration.rounding` = `radiusFrame` 10 (56 until #109), shaped by `decoration.rounding_power` =
    `radiusFramePower` 4 (a boxier squircle, #85)
  - active border color = `accent`, inactive = `frameInactive` `#909090` (#128; both were
    `glassBorderBar` from #100). Alex's own rule hides the border of a lone tiled window.
- So the frame only exists when a window is open. An empty workspace shows the plain
  wallpaper.
- Mockup position: frame spans x 0–1893, y 97–995 (the mockup's window is slightly
  off-center to the left). Implementation: the dots and the compact status reserve
  their space with a layer-shell exclusive zone (`reservedTop` 28: `marginTop` +
  `dotSize`; `reservedBottom` 64: `statusBottom` + `statusHeight`; v2, #97), and windows keep `gapsOut` 16 from it (#9, #59).

## Workspace dots (top center, same in both states)

- One dot per **occupied** workspace, plus the active one even when it's empty. Sorted
  by workspace number.
- Dots `dotSize` 8, `dotPitch` 16 (gap 8), the row centred on the monitor. Vertically
  centred between the screen edge and the window frame: (`reservedTop` 28 + `gapsOut` 16
  physical px) / 2 below the edge, so 19 at scale 1.6 (Alex, #146).
- The active workspace is a capsule `dotActiveWidth` 24 × 8 in `dotActive` (white
  .92); others are dots in `dotInactive` (white .40). When the active workspace
  changes the capsule's width animates (`durNormal`, growing `easeEnter`, shrinking
  `easeExit`) and the dots after it slide with it.
- Click: switch to that workspace. Scroll over the row: previous/next workspace.
- When a dot appears or disappears it scales 0 ↔ 1 (`durFast`, `easeEnter` /
  `easeExit`) and the row re-centers with `durNormal`.
- Shown on **every monitor**, each with its own workspaces.

## Compact status (bottom-left)

| Element | Size | Notes |
|---|---|---|
| Clock | `fontClockSmall` 15, `fontWeightMedium` | `HH:mm` |
| Battery | `batteryBar` 22 × 11, stroke 1.5, nub 1.5 × 4 | `BatteryIcon.qml`: **one fill bar** proportional to the charge. Hidden without a battery; `batteryLow` under 15%. While charging, a solid Lucide `zap` (`batteryBarBolt` 10) sits on the body's centre: `onFill` over the fill bar, `textPrimary` beside it (Alex, #114; it was a separate `iconStatus` item). |
| Wi-Fi | `iconStatus` 15 | Signal level; crossed out when off or disconnected. |

A row centred vertically between the window frame's bottom edge and the screen edge:
(`reservedBottom` 64 + `gapsOut` 16 physical px) / 2 above the edge, so 37 at scale 1.6
(Alex, #123; it was on the active pills' row, 46). It starts at `statusX` 32; items
`statusGap` 14 apart, vertically centred. No scrim: every item casts `shadowText`
(`TextShadow.qml`).

## Pull-up hint (bottom center)

- **Arc peek**: a small arc that **floats above the screen edge**: chord
  `arcPeekChord` 160, rise `arcPeekRise` 12, its chord ends `arcPeekBaseline` 16
  above the edge, `arcStroke` 2, `arcPeekColor` (white .55), round caps. It is the
  arc that grows into the active arc.
- **Hover** (area `arcPeekHitWidth` × `arcPeekHitHeight` 240 × 56 on the edge): the
  peek grows to chord 200, rise 16, white .80 (`durFast`, OutBack; back with
  `easeExit`), and the chevron lifts `chevronHoverLift` 4.
- **Chevron**: `Chevron.qml` pointing up, 14 × 6, stroke 1.75, `chevronColor`
  (white .70), `chevronArcGap` 8 above the resting peek's apex.
- Opening the active state:
  - **click** the chevron or arc peek (always on)
  - **hover the bottom screen edge** (optional, setting `revealOnEdgeHover`,
    default off). When on, a short delay (about 150 ms) avoids opening by accident.

## Other monitors

Monitors other than the primary show workspace dots and compact status only: no arc
peek and no active state.
