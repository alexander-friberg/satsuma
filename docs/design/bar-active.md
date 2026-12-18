# bar-active.png — active state (shell overlay)

![bar-active](bar-active.png)

The shell's open state. The user has pulled the bar up: the desktop behind is
blurred and dimmed, and the full bar with the arc launcher is shown.

**v2 (#98):** the active bar follows [v2/bar-active.png](v2/bar-active.png) and the
[v2 spec §4–5](v2/README.md): thin glass pills along the bottom, the arc grown from
the peek, the light clock with the date, and the icons' hover circle and name tag.
Sizes below are the current tokens.

**One bar (Alex, #86):** the active state is not a second bar on top of the inactive
one. The bar's own elements change in place: the compact clock grows into the large
clock, the arc grows from its peek and the pills appear. The dim and blur are a
separate layer behind the bar.

Values reference [tokens.md](tokens.md). Canvas 1920 × 1080.

---

## Background

- The wallpaper and any windows are blurred by **Hyprland's layer blur** on the shell's
  overlay layer, then dimmed with `wallpaperDim` (black .38: "dimmed to 62 %").
- The faint rounded rectangle visible in the mockup is the **window frame**
  (Hyprland border) seen through the blur. The shell does not draw it.
- Bottom of screen: a gradient `scrimHeight` 280 high, transparent → `scrimBar`
  (black .55).

## Layout (left → right along the bottom)

The pills share one row (the inactive status sits lower since #123): `pillHeight` 36, top y 1016, bottom
`statusBottom` 28 above the edge. `marginX` 32 from the screen edges, `gapPills` 8
apart. Every pill is thin glass (`Pill.qml`): radius `radiusBarPill` 10, fill
`glassFillBar` (blurred behind), 1 px `glassBorderBar`, icons `iconPill` 16 at 1.75,
text 13, icon → text `pillContentGap` 6.

| Element | Position | Size | Content |
|---|---|---|---|
| Battery | x = `marginX` 32 | 80 | The battery glyph (`BatteryIcon.qml`) + the percentage. Hidden without a battery. Click: battery card. |
| Mail (notification center) | after the battery | 56 | Lucide `mail` + the unread count as text, hidden at 0. **No badge** (v2). Click: notification card. |
| Quick settings | 8 left of power | 152 | Four segments `quickSegmentWidth` × `quickSegmentHeight` 36 × 28, `quickPadding` 4 inside: `bluetooth`, `wifi`, `volume-2`, `sun`. A segment hovered, pressed or whose card is open shows `fillPressed`, radius 7 (replaces v1's pressed ring). |
| Power | ends at x = 1920 − `marginX` | 44 | Lucide `power`. |
| Arc launcher | centred at x = 960 | chord `arcWidth` 560, rise `arcHeight` 70, chord ends `arcBottom` 80 above the edge, `arcStroke` 2, `arcColor` (white .45) | 5 icons above the arc, see below. |
| Clock | centred inside the arc | `fontClockLarge` 44, `fontWeightLight` | `HH:mm`, 24-hour, its baseline `clockBaselineBottom` 88 above the edge. |
| Date | centred under the clock | `fontBody` 12, `textSecondary` | `ddd d MMM` (`Thu 17 Dec`), its baseline `dateBaselineBottom` 64 above the edge. New in v2. |

Top center: workspace dots (see bar-inactive.md, identical in both states).

## Arc launcher

- Five icons at **equal x steps**: centres `arcIconSpacing` 120 apart (x 720 / 840
  / 960 / 1080 / 1200), each `arcIconOffset` 38 above the arc measured vertically
  at its x, so the centre one is highest.
- Slots, left → right: browser (`globe`), terminal (`terminal`), files (`folder`),
  music (`music`), settings (`settings`). Lucide at `iconLauncher` 24, stroke 1.5,
  `textPrimary`. The apps are a config list (`Config.launcherApps`).
- Hover: a `arcIconHit` 48 circle fills with `fillPressed`, and a **name tag** shows
  the app's name `nameTagGap` 8 above it: `fontCaption` 11 on a `glassFill` chip 22
  high, 1 px `glassBorder`, radius 4, padding 8. No lift or scale (v2). Click:
  launch the app, then return to the inactive state.

## Interactions

| Target | Click | Scroll | Right-click |
|---|---|---|---|
| Battery | Open Battery card (health, power profile) | – | – |
| Mail | Open notification card | – | – |
| Bluetooth / Wi-Fi icon | Toggle on/off | – | Open detail card |
| Volume icon | Toggle mute (icon shows muted state) | Adjust ±5% | Open Volume card |
| Brightness icon | Toggle night mode (icon swaps `sun` → `moon`) | Adjust ±5% | Open Brightness card |
| Power | Open Power card (lock, log out, suspend, reboot, shut down; each acts immediately, no confirmation) | – | – |
| Arc icon | Launch app, close overlay. Keys **1–5** do the same for the icons left → right (Alex, #117) | – | – |
| Empty area / `Esc` | Close overlay | – | – |

Cards open above the element that opened them, using `Card.qml`. All cards:
[cards.md](cards.md). Placement in context: [context-volume-card.md](context-volume-card.md).

## Transition: inactive → active (total ≤ `durMax`; v2 spec §5)

1. **0 ms**: the arc grows from the peek to the open arc: chord 160 → 560, rise 12 →
   70, chord ends y 1064 → 1000, colour .55 → .45 (`durNormal`, OutBack 1.2).
2. **0 ms**: the chevron fades out (`durFast`, `easeExit`). The backdrop's blur and
   dim fade in (`durNormal`).
3. **0 ms**: the status becomes the pills. The clock moves to the centre and grows
   from 15 to 44 (and goes from 500 to 300); the date fades in under it. The status
   battery (with its bolt, #114) and Wi-Fi fade out where they are while the four pills fade in and
   rise `barSlide` 8 (`durNormal`). The battery doesn't travel (v2; #86 moved it).
4. **80 ms** (`arcIconDelay`): the arc icons fade in and rise `arcIconRise` 12 along
   the arc, centre first, then outward in pairs `stagger` 30 ms apart, `durFast`
   each: the last pair is done at 80 + 2 × 30 + 150 = 290 ms.

Active → inactive is the reverse, all together with `easeExit`, in `durClose` 200 ms.
