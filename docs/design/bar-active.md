# bar-active.png — active state (shell overlay)

![bar-active](bar-active.png)

The shell's open state. The user has pulled the bar up: the desktop behind is
blurred and dimmed, and the full bar with the arc launcher is shown.

**Minimal (Alex, #87):** the active bar is smaller and lighter than the mockup: pills
56 high, icons 28 in pills and 40 on the arc, the clock 48, and one line weight,
`stroke` 3, everywhere. Sizes below are the current tokens, not the mockup's.

**One bar (Alex, #86):** the active state is not a second bar on top of the inactive
one. The bar's own elements change in place: the compact clock grows into the large
clock, the battery moves to the row's left end, the arc rises from its peek and the
pills appear. The dim and blur are a separate layer behind the bar.

Values reference [tokens.md](tokens.md). Canvas 1920 × 1080.

---

## Background

- The wallpaper and any windows are blurred by **Hyprland's layer blur** on the shell's
  overlay layer, then dimmed with `wallpaperDim`.
- The faint rounded rectangle visible in the mockup is the **window frame**
  (Hyprland border, `outline`, `strokeFrame` 6, `radiusFrame` 56) seen through the
  blur. The shell does not draw it.
- Bottom of screen: `scrim` gradient (transparent → `#0f0f12`) behind the bar so
  outlines stay readable on bright wallpapers.

## Layout (left → right along the bottom)

All bottom elements sit `marginBottom` 40 from the screen bottom, vertically
centered on the same line.

| Element | Position | Size | Content |
|---|---|---|---|
| Battery | x = `marginX` 56 | `batterySmall` 68 × 28 | The inactive state's battery (Alex, #84): since #97 the v2 status glyph (`BatteryIcon.qml`, one fill bar), scaled up to `batterySmall` here until the v2 battery pill (#98). Hidden when the machine has no battery. Click opens the Battery card. |
| Mail (notification center) | `gapBatteryMail` 72 right of battery | Pill `pillNarrowWidth` 104 × `pillHeight` 56 | Lucide `mail`, `iconPill`. Unread-count badge (see components). |
| Arc launcher | centered at x = 960 | chord `arcWidth` 600, rise `arcHeight` 80, `stroke` 3, `outlineInBar` | 5 icons above the arc, see below. |
| Clock | centered under the arc apex | `fontClockLarge` 48 | `HH:mm`, 24-hour. |
| Quick settings | right group, `gapPills` 40 left of power | Pill 192 × 56 | `bluetooth`, `wifi`, `volume-2`, `sun` at `iconPill`, evenly spaced. |
| Power | x = 1920 − `marginX` − 104 | Pill 104 × 56 | Lucide `power`. |

Top center: workspace dots (see bar-inactive.md, identical in both states).

## Arc launcher

- Five slots placed along a curve parallel to the arc, about 40 px above it, at equal
  angle steps. The center slot is highest, the outer two sit near the chord ends.
- Slots, left → right: browser (`globe`), terminal (`terminal`), files (`folder`),
  music (`music`), settings (`settings`). Icons at `iconLauncher` 40, color `text`.
- The apps are set in a config list (`shell/config/launcher.json` or similar). Changing
  an app does not touch the component.
- Hover: icon lifts 8 px along the arc's normal and scales to 1.1, `durFast`,
  `easeEnter`. Click: launch the app, then return to the inactive state.

## Interactions

| Target | Click | Scroll | Right-click |
|---|---|---|---|
| Battery | Open Battery card (health, power profile) | – | – |
| Mail | Open notification card | – | – |
| Bluetooth / Wi-Fi icon | Toggle on/off | – | Open detail card |
| Volume icon | Toggle mute (icon shows muted state) | Adjust ±5% | Open Volume card |
| Brightness icon | Toggle night mode (icon swaps `sun` → `moon`) | Adjust ±5% | Open Brightness card |
| Power | Open Power card (lock, log out, suspend, reboot, shut down; each acts immediately, no confirmation) | – | – |
| Arc icon | Launch app, close overlay | – | – |
| Empty area / `Esc` | Close overlay | – | – |

Cards open above the element that opened them, using `Card.qml`. All cards:
[cards.md](cards.md). Placement in context: [context-volume-card.md](context-volume-card.md).

## Transition: inactive → active (total ≤ `durMax`)

1. **0 ms**: blur and dim fade in (`durNormal`, `easeEnter`). Scrim fades in.
2. **0 ms**: the arc rises from its peek position to full height (`durNormal`,
   `easeEnter`). The chevron fades out (`durFast`, `easeExit`).
3. **+60 ms**: arc icons rise into place one by one, `stagger` 30 ms, each
   `durFast`, `easeEnter` (so the last one finishes at 60 + 4·30 + 150 = 330 ms).
4. **0 ms**: the clock moves from bottom-left to center under the arc and grows from
   `fontClockSmall` to `fontClockLarge` (`durNormal`, `easeEnter`). The battery
   moves from the compact status to the row's left end (`durNormal`, `easeEnter`;
   the same glyph, #84, #86). The charging bolt and Wi-Fi fade out (`durFast`) as
   mail, quick settings and power fade and slide up 16 px into place.

Active → inactive runs the same steps in reverse using `easeExit`, without stagger.
