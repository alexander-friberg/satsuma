# Satsuma v2 — design spec

Alex's redesign (#93). v2 replaces the v1 look: **frosted glass and hairlines instead
of thick outlines**, smaller and lighter type, fixed small radii, and an arc that
sits small at rest and grows when the bar opens. The layout and behaviour of v1
stay: one bar with two states (#86), cards over the bar, the arc launcher, the
Spotlight-style launcher.

**Status:** specification. The values below become tokens in
[`tokens.md`](../tokens.md) issue by issue (see [Implementation](#11-implementation));
until a value is in tokens.md, the code must not use it. Where v2 and the v1 docs
disagree, v2 wins for everything it shows. The v1 docs stay valid for what v2
doesn't cover ([§10](#10-what-v2-keeps-from-v1)).

## Mockups

| File | Content |
|---|---|
| [`bar-inactive.png`](bar-inactive.png) | Inactive state: small arc peek, status row, workspace dots (spec panel on the image) |
| [`bar-active.png`](bar-active.png) | Active state: grown arc, arc icons with a hover tag, clock and date, glass pills (spec panel) |
| [`arc-growth.png`](arc-growth.png) | The arc's four stages (rest, hover, opening, open), the open sequence, and v1 vs v2 pill |
| [`card-components.png`](card-components.png) | Card components with measurements, and the new colour tokens |
| [`cards.png`](cards.png) | Every card: notifications, sound, display, Wi-Fi, Bluetooth, power, battery, notifications empty |
| [`context-launcher.png`](context-launcher.png) | The app launcher on the desktop (spec panel) |
| [`context-volume-card.png`](context-volume-card.png) | The sound card opened from quick settings, over the active bar |

The mockups are drawn at 2× the design canvas (3840 × 2160; `arc-growth.png` is a 3840 × 1520 strip at the same scale). Every value in this
doc (and on the mockups' spec panels) is in px at 1920 × 1080, and one design px is
one logical px (design doc §1.5; one physical px until #113). `@.45` means white at 45 % opacity unless a
colour is given. `14/600` means font size 14, weight 600.

The card sheets ([`card-components.png`](card-components.png), [`cards.png`](cards.png))
still show the v1 bar and window frame in the background: that is backdrop, not
part of v2.

---

## 1. Principles (replacing design doc §1.1, §1.2, §1.4)

- **Glass, not outlines.** Surfaces are a dark translucent fill (`glassFill`) that
  Hyprland blurs, with a 1 px hairline border (`glassBorder`). There are no 3–5 px
  outlines any more, and no outline colour (`#909090` / `outline`) in the shell.
  State is shown with **white fills** (hover, pressed, selected), never with a ring.
- **Colour.** Text and glyphs are white at fixed opacities (`textPrimary`,
  `textSecondary`, `textTertiary`). The one colour is `accent` `#6d9863` (toggles
  on, active chips). Everything else is white or black at an opacity.
- **Rounding.** Fixed small radii instead of "everything in the bar fully round":
  pills 10, cards 16 (launcher 20), rows 8, tiles 12, buttons 6. Fully round stays
  for the search field, toggles, capsule sliders, icon chips, the arc icons' hover
  circle and the workspace dots.
- **Type.** Still one family: the mockups use JetBrains Mono (installed with every
  weight). v2 uses **weights 300, 400, 500 and 600**; v1 allowed only regular (and
  bold badge digits). Sizes are much smaller: 11–15 in cards and the bar, clock 44.
- **Icons.** Lucide, smaller (14–24) and thinner: stroke 1.5–1.75 (v1: 2).
- **Grid.** 4 px inside cards; the bar keeps the 8 px grid.
- **Shadows.** Cards cast a soft shadow (`shadowCard`). Text on the bare wallpaper
  (inactive status) gets a small text shadow for legibility.
- **Motion.** Same tokens and curves as v1 (§1.3: `durFast` 150, `durNormal` 250,
  OutBack 1.2 in, OutCubic out, `stagger` 30, nothing over 350 ms). New: closing
  the active state takes **200 ms**.

## 2. New tokens

### Colour

| Token | Value | Use |
|---|---|---|
| `glassFill` | `rgba(30,30,34,.72)` | Card fill (blurred by Hyprland) |
| `glassFillBar` | `rgba(30,30,34,.45)` | Bar pills ("glass @.45") |
| `glassBorder` | `rgba(255,255,255,.10)` | Card hairline, search field border (`.10`) |
| `glassBorderBar` | `rgba(255,255,255,.14)` | Bar pill hairline |
| `separator` | `rgba(255,255,255,.08)` | Card title separator, section separators |
| `fillTile` | white `.06` | Notification tiles |
| `fillHover` | white `.08` | Row hover, search field, segmented track |
| `fillControl` | white `.12` | Slider track, icon chip, row press, selected launcher row |
| `fillSelected` | white `.18` | Selected segment, toggle off track |
| `fillPressed` | white `.14` | Arc icon hover circle, quick-settings segment whose card is open |
| `textPrimary` | white `.92` | Titles, labels, values on dark |
| `textSecondary` | white `.55` | Status, body, values, date, arc at rest (`.55`) |
| `textTertiary` | white `.45` | Section labels, ages, footer, hints, placeholder |
| `accent` | `#6d9863` | Toggle on, active icon chip (same value as v1 `switchOn`). Dynamic since #125; marks on it use `textOnAccent`, not white (tokens.md) |
| `onFill` | `#1c1c20` | Icon drawn on a capsule slider's white fill |
| `shadowCard` | `0 12 32 rgba(0,0,0,.40)` | Cards |
| `shadowLauncher` | `0 24 60 rgba(0,0,0,.45)` | Launcher card |
| `shadowText` | `0 1 2 rgba(0,0,0,.35)` | Inactive status text and glyphs |

### Type

| Use | Size / weight | Colour |
|---|---|---|
| Active clock | 44 / 300 | `textPrimary` |
| Inactive clock | 15 / 500 | `textPrimary` |
| Card title | 14 / 600 | `textPrimary` |
| Launcher result name | 14 / 400 (500 selected) | `textPrimary` |
| Row label, notification app | 13 / 400, app 13 / 600 | `textPrimary` |
| Pill text (78%, mail count) | 13 / 400 | `textPrimary` |
| Status, body, values, buttons, segments | 12 (buttons and segments 500) | `textSecondary` / `textPrimary` |
| Date under the clock | 12 / 400 | `textSecondary` |
| Section label (`OUTPUT`, `HEALTH`…), age, arc icon tag, footer | 11 (section label 600, uppercase) | `textTertiary` |
| Launcher input | 18 / 400 | `textPrimary`, placeholder `textTertiary` |

---

## 3. Inactive bar — [`bar-inactive.png`](bar-inactive.png)

No scrim: the status sits on the wallpaper (or windows) with `shadowText`.

| Element | Spec |
|---|---|
| **Status row** | x = 32, centred vertically between the window frame's bottom edge and the screen edge (Alex, #123; the image shows it on the active pills' row, top y 1016). Items `gap` 14, vertically centred. |
| Clock | `HH:mm`, 15 / 500 |
| Battery | Glyph 22 × 11, stroke 1.5, nub 1.5 × 4. **One fill bar**, proportional to the charge, instead of v1's six segments. Also used in the battery pill and the battery card. |
| Wi-Fi | Lucide `wifi` 15 |
| **Arc peek** | Chord 160, rise 12, stroke 2, white `.55`, round caps, centred. It **floats above the screen edge**: chord ends at y 1064. Hit area 240 × 48 (#148; was 56). |
| Peek hover | Grows to chord 200, rise 16, white `.80` (`durFast`, OutBack) |
| **Chevron** | 14 × 6, stroke 1.75, white `.70`, 8 above the arc's apex. On peek hover it lifts 4. |
| **Workspace dots** | Vertically centred between the screen edge and the window frame (Alex, #146; the image shows top 20), dots 8 × 8, gap 8, centred on the monitor. Active = a **24 × 8 capsule** at white `.92`; others white `.40`. The width animates when the active workspace changes. |

## 4. Active bar — [`bar-active.png`](bar-active.png)

### Backdrop

Blur 24, dimmed to 62 %, and a bottom scrim 280 high (transparent → black `.55`).

### Arc and launcher icons

| Element | Spec |
|---|---|
| Arc | Chord 560 (x 680–1240), rise 70, chord ends (baseline) at y 1000 = 80 above the edge. Stroke 2, white `.45`, round caps. It is the peek, grown ([§5](#5-open-and-close--arc-growthpng)). |
| Icons | Lucide 24, stroke 1.5, colour `textPrimary`. Centres at x 720 / 840 / 960 / 1080 / 1200 (**equal x steps of 120**, not equal angles as in v1), each **38 above the arc** measured vertically at its x (centre icon at y ≈ 892, outer ones ≈ 943). |
| Icon hit area | 48 circle |
| Icon hover | The 48 circle fills with `fillPressed` (white `.14`), and a **name tag** appears 8 above it: the app's name, 11, on a small dark chip 22 high (`glassFill`, border 1 `glassBorder`, radius 4, padding about 8). v1's hover lift and scale are gone. |

### Clock

`HH:mm` 44 / 300, centred, top at y 950, inside the arc. Under it the **date**,
`Thu 17 Dec` (`ddd d MMM`), 12, `textSecondary`. The date is new in v2.

### Pills

All pills: height 36, top y 1016 (bottom 28 above the edge), radius 10, fill
`glassFillBar` + Hyprland blur, border 1 `glassBorderBar`, icons 16 at stroke 1.75,
text 13. Screen margin 32, gap 8 between pills.

| Pill | Width | Content |
|---|---|---|
| Battery | 80 | Battery glyph + percentage (`78%`). Click: battery card. |
| Mail | 56 | Lucide `mail` + the unread count as text (`3`). **No badge** any more (v1's `Badge`). |
| Quick settings | 152 | Four segments 36 × 28 (Bluetooth, Wi-Fi, volume, brightness), 4 padding around. A segment hovered, pressed, or whose card is open: fill `fillPressed`, radius 7. This replaces v1's pressed ring. |
| Power | 44 | Lucide `power`. |

Left group: battery at x 32, mail after it. Right group: power ending at x 1888,
quick settings 8 to its left.

## 5. Open and close — [`arc-growth.png`](arc-growth.png)

The arc's four stages (drawn at 70 % on the sheet):

| Stage | Arc |
|---|---|
| 1 Rest | Chord 160, rise 12, baseline y 1064, white `.55`, chevron `.70` |
| 2 Hover | Chord 200, rise 16, white `.80`, chevron lifts 4 (`durFast`, OutBack) |
| 3 Opening (~125 ms) | Chord, rise and baseline animate together; the first (centre) icon starts fading in at 80 ms |
| 4 Open | Chord 560, rise 70, baseline y 1000, white `.45`; OutBack overshoots about 4 % wider, then settles |

**Open sequence** (≤ 350 ms):

1. **0 ms**: the arc grows from rest to open: baseline y 1064 → 1000, chord 160 →
   560, rise 12 → 70 (`durNormal`, OutBack 1.2).
2. **0 ms**: the chevron fades out (`durFast`, OutCubic). The backdrop's blur and
   dim fade in (`durNormal`).
3. **0 ms**: the status becomes the pills. The clock moves to the centre and grows
   from 15 to 44. The status battery and Wi-Fi fade out while the four pills fade in
   and rise 8 (`durNormal`). Unlike #86, the battery doesn't travel: the status
   glyph fades out and the battery pill fades in.
4. **80 ms**: the arc icons fade in and rise 12 along the arc, **centre first, then
   outward in pairs**, 30 ms apart, `durFast` each: the last pair is done at
   80 + 2 × 30 + 150 = 290 ms.

**Close:** the same steps reversed, OutCubic, no stagger, **200 ms** in total.

## 6. Card components — [`card-components.png`](card-components.png)

| Component | Spec |
|---|---|
| **Card** | Width 320, radius 16, padding 16. Fill `glassFill` + Hyprland blur, border 1 `glassBorder`, shadow `shadowCard`. Title row 24 high: title 14 / 600 left, an optional trailing element right (text button, toggle, value). Under it a separator, 1 px `separator`, with 10 above and below. The **close `x`** stays at the right end of the title row, after any trailing element; **no window controls, no hamburger** ([Q1](#q1), Alex). |
| **Section label** | Uppercase, 11 / 600, `textTertiary` (`SECTION`, `OUTPUT`, `KNOWN NETWORK`, `HEALTH`…). |
| **Toggle** (replaces v1 Switch) | 30 × 18, radius 9. Knob 14, `#fff` (on: `textOnAccent`, #125), inset 2, shadow `0 1 3 @.35`. Off: track `fillSelected` (white `.18`). On: track `accent`. The knob travels 12 (`durFast`, OutBack). |
| **Text button** | Height 24, padding 0 10, radius 6, 12 / 500. Fill white `.10`, hover `.16`, pressed `.22`. ("Clear all", "Hover" on the sheet shows the hover state.) |
| **Capsule slider** (replaces v1 Slider, "Control Center style") | Height 26, radius 13. Track `fillControl`, fill white `.88`. The icon (14) sits inside the fill, 8 from its left, in `onFill`. The value (`62%`) is right of the track, 12, `textSecondary`, in a column 34 wide. |
| **Meter** | Height 4, radius 2, track white `.12`, fill white `.85`. Read-only (battery health). |
| **Segmented control** (replaces v1 profile tiles) | Height 28. Track radius 8, padding 2, `fillHover`. Segments radius 6; the selected one is `fillSelected` with shadow `0 1 2 @.30`. Labels 12 / 500, unselected at `.75`. The selection slides (`durFast`). |
| **List row** | Height 32, padding 0 8, radius 8, gap 10, rows 2 apart. Rows reach 8 outside the card padding, so their text lines up with the title. Label 13 / 400, status 12 `textSecondary` (right). Hover `fillHover`, pressed `fillControl`. **No outlines**, selected included. |
| **Icon chip** | 24 circle, icon 14, fill `fillControl`; **active** (connected network or device) fill `accent`, icon `textOnAccent` (#125). Rows for outputs and actions use a **plain icon** (no chip). A **check** (14) on the right marks the selected row (sound output). |
| **Notification tile** | Radius 12, padding 10 12, fill `fillTile`, tiles 6 apart. App chip 28, radius 7, icon 16. App 13 / 600, age 11 `textTertiary` (right), body 12 `textSecondary`, at most 2 lines. Hover reveals a dismiss `×` (14, `.55`) top-right. |
| **Search field** (launcher only, still a full pill) | Height 44, radius 22, padding 0 16, fill `fillHover`, border 1 `glassBorder`. Icon 18 at `.60`, input 18 / 400, placeholder `textTertiary`. |

## 7. Every card — [`cards.png`](cards.png)

Titles change: **Sound** (v1 Volume), **Display** (v1 Brightness). The sample data
(62 %, 312 cycles, network names…) is illustrative.

| Card | Title row trailing | Body |
|---|---|---|
| **Notifications** | Text button "Clear all" | Notification tiles, newest first. |
| **Notifications, empty** | – | Centred Lucide `bell` in `textTertiary`, then "No notifications" 12 `textSecondary` (v1: mail glyph, "All caught up"). |
| **Sound** | – | Capsule slider (volume icon) + value; "Mute" row with a toggle; separator; `OUTPUT` label; outputs as plain-icon rows, the active one with a check. |
| **Display** | – | Capsule slider (`sun`) + value; "Night mode" row with a toggle; warmth capsule slider (`moon`) + value; hint "Warmth shows only while night mode is on." 11 `textTertiary`. The warmth slider is always shown, greyed out (`opacityDisabled`) while night mode is off ([Q2](#q2), Alex). |
| **Wi-Fi** | Toggle (master) | `KNOWN NETWORK` label, the connected network as a row with an active (green) chip; `OTHER NETWORKS` label, the rest with grey chips. A lock on the right marks secured networks. Signal strength in the chip's wifi glyph. |
| **Bluetooth** | Toggle (master) | `DEVICES` label; devices as chip rows (headphones, keyboard, phone glyphs); connected = active chip + status "connected". |
| **Power** | – | Plain-icon rows Lock, Log out; separator; Suspend, Reboot, Shut down. Keyboard focus shows as the row's fill (Lock in the mockup). Actions still run immediately (design doc §3.3). |
| **Battery** | Percentage (`78%`, 13) | Glyph + "3 h 40 min remaining" 12 `textSecondary`; separator; `HEALTH`: "Maximum capacity" + 91 % with a meter under it, "Capacity 45.6 / 50.0 Wh", "Cycles 312" (label `textSecondary`, value `textPrimary` right); separator; `POWER MODE`: segmented control Saver / Balanced / Perform. |

**Placement** ([`context-volume-card.png`](context-volume-card.png)): a card sits 12
above the pills (v1 `cardOffset` 24), centred on its opener and clamped to the
screen margin 32. The sound card in the mockup is clamped: its right edge lines up
with the power pill's. The segment that opened it shows `fillPressed`.

## 8. Launcher — [`context-launcher.png`](context-launcher.png)

Spotlight-style, centred, top at 22 % of the screen height (240 at 1080; v1 24 %).

| Element | Spec |
|---|---|
| Card | Width 640, radius 20, padding 12, `glassFill` + blur, border `glassBorder`, shadow `shadowLauncher`. |
| Search | The search field (§6): height 44, radius 22, input 18. |
| Section label | `APPLICATIONS`, 11 / 600 `textTertiary`, margins 14 above, 8 left, 6 below. |
| Result row | Height 40, radius 10, padding 0 8, gap 12. App chip 28 (radius 7) with the app's icon; name 14 (500 when selected); the app's kind right-aligned, 12 `textTertiary` ("Terminal", "Text editor": the desktop entry's generic name). |
| Selected row | Fill `fillControl` (`.12`) and a `↵` hint at the right end. |
| Footer | `↑↓ select   ↵ open   esc close`, 11 `textTertiary`, right-aligned, under a separator. |

## 9. Hyprland

- **Blur behind glass:** layer rules with `blur` and `ignore_alpha` on
  `satsuma-card`, `satsuma-launcher` and `satsuma-bar` (pills), as on
  `satsuma-overlay` today. `ignore_alpha` keeps fully transparent areas unblurred;
  the threshold should keep text and glyph edges unblurred too.
- **One blur strength:** the mockups name blur 24 (backdrop) and 20 (pills), but
  Hyprland's blur size is a single global setting (`decoration.blur`). Agent
  decision: one value, tuned so the backdrop looks like the mockup; the pills share
  it.

## 10. What v2 keeps from v1

- Behaviour: design doc §3 (states, open/close, modules, cards one at a time, power
  actions without confirmation, keybinds, multi-monitor). Cards are still built on
  one `Card` component.
- The one-bar architecture (#86): the status row and the pills are one bar that
  changes in place.
- Lock screen (`lock-screen.md`): not redesigned by the mockups; restyled with v2 parts ([Q4](#q4), #101).
- Window frame (Hyprland border and rounding, #85): not shown in v2; the border becomes a hairline ([Q3](#q3), #100).
- Wi-Fi password entry (#70), notification scrolling, the warmth slider's
  behaviour, keyboard navigation in cards and the launcher: same behaviour, v2
  styling.
- Battery low (< 15 %): v2 shows no low state. Agent decision: the battery fill
  turns `batteryLow` `#986363`, as in v1.

### Agent decisions (confirmed by Alex, #93)

- The arc's rest baseline is **y 1064** (from the open sequence). The inactive
  spec panel also says "12 above the screen edge", which would be y 1068.
- "Dim to 62 %" reads as **brightness 62 %**, i.e. black at `.38` over the blur
  (v1: `.40`).
- The quick-settings pill's "4 × 36 + 3 pad" reads as four 36-wide segments with 4
  padding on each side (= 152, and 36 − 28 = 8 vertically).
- The mail pill at 0 unread shows only the icon. The pill keeps its width (56).
- App chips with "radius 7 (squircle)" are drawn as ordinary rounded rectangles
  (radius 7): QML rectangles only round with circular arcs. Squircle corners
  would need a custom shape, which can come later if wanted.
- One Hyprland blur strength (§9).

## Decided questions

All four answered by Alex on #96, #100 and #101.

<a id="q1"></a>**Q1. Card controls.** v2 cards have no close `x`, no window controls
(expand / minimize / exit) and no hamburger, all of which v1 required on shell cards
(design doc §3.4). **Decided:** keep the close `x`; drop the window controls and the
hamburger. (Issue #96)

<a id="q2"></a>**Q2. Display card warmth slider.** v1 shows the warmth slider only
while night mode is on. The v2 mockup shows it with night mode on, plus the hint
"Warmth shows only while night mode is on.". Proposal: the slider always stays
visible, greyed out (`opacityDisabled`) while night mode is off, with the hint
under it. **Decided: ok.** (Issue #96)

<a id="q3"></a>**Q3. Window frame.** The Hyprland border is still 6 px `#909090`, the
last thick outline. Proposal: 1 px at white `.14` (the pills' hairline); rounding
56 / power 4 unchanged. **Decided: ok.** (Issue #100; rounding later set to 10 by Alex, #109)

<a id="q4"></a>**Q4. Lock screen.** v2 doesn't redesign it. Proposal: restyle it with v2
parts: clock 44 / 300 with the date under it, the password field as the v2 search
field, `glassFill` behind it. **Decided: ok.** (Issue #101)

## 11. Implementation

| Issue | Scope | Depends on |
|---|---|---|
| #94 | Foundations: tokens (§2), design doc §1 rewrite, type weights, Hyprland blur rules (§9) | – |
| #95 | Card components (§6) | #94 |
| #96 | Every card (§7) and placement | #95 |
| #97 | Inactive bar (§3) | #94 |
| #98 | Active bar, backdrop and open / close (§4, §5) | #97 |
| #99 | Launcher (§8) | #95 |
| #100 | Window frame (Q3) | – |
| #101 | Lock screen (Q4) | #95 |
