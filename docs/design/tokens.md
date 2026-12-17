# Design tokens

The single source of truth for every color, size, font and timing in Satsuma.
`shell/theme/Theme.qml` mirrors this file one-to-one, and the Hyprland Lua config
takes its values from here too. If a value is not in this file, it does not exist
yet: add it here first (and note it in the devlog), then use it.

All sizes are **px at 1920×1080**, one design px = one physical px on any monitor scale (design doc §1.5, #20).
Values were measured from the mockups in this folder.

> Qt color note: QML writes alpha first, `#AARRGGBB`. Hyprland writes `rgba(RRGGBBAA)`.

---

## Color

### Outline (v1 rule 1.2: one outline color)

> v1. v2 has no outline colour (design doc §1.2, #94); these stay until the last
> v1 component moves to v2 (#95–#101).

| Token | Value | Notes |
|---|---|---|
| `outline` | `#909090` | Every component outline, the arc, the window border. |
| `outlineInBar` | `#d9909090` | Same color at 85% opacity, used over the bar's dark scrim (reads ≈ `#7f8081` / `#8a8a8b` in the mockup). |

There is **no accent outline**. The cream frame in `bar-inactive.png` (`#ccc6a5`) is
retired: the window frame uses `outline` like everything else.

### Surfaces

| Token | Value | Notes |
|---|---|---|
| `surface` | `#2d2d2d` | Fill for cards, popups and the launcher card. |
| `scrim` | `#0f0f12` | Bottom stop of the bar gradient. Gradient runs from fully transparent to `scrim`, bottom-anchored. |
| `scrimHeight` | `240` | Height of the active-state bottom scrim gradient (covers arc and pills). Agent decision #20, Alex to confirm. |
| `wallpaperDim` | `#66000000` | Black at 40% laid over the blurred wallpaper in the active state. Tune by eye, not by mockup (the mockup blur is baked in). |

### Content (color lives only *inside* components)

| Token | Value | Notes |
|---|---|---|
| `text` | `#ffffff` | All text and icons. |
| `textMuted` | `#a6a6a6` | Secondary text: timestamps, notification bodies, status ("connected"), placeholders, hints. 5.7:1 on `surface`. Not an outline color. |
| `divider` | `#ffffff` | 1px rule under card titles. |
| `switchOn` | `#6d9863` | ON fill. |
| `switchOnRing` | `#b2c8ac` | Thin light ring just inside the ON fill. |
| `switchOff` | `#986363` | OFF fill. Also the battery-low color. |
| `switchOffRing` | `#c8acac` | Thin light ring just inside the OFF fill. |
| `switchNeutral` | `#d9d9d9` | Fill for a general switch with no on/off meaning. |
| `dotActive` | `#d9d9d9` | Current workspace dot. |
| `dotInactive` | `#575757` | Other occupied workspace dots. |
| `batteryLow` | → `switchOff` | Battery below 15%. Alias, not a new color. |
| `batteryFill` | → `dotActive` | Battery glyph charge segments (`#d9d9d9` in bar-inactive.png). Alias, not a new color. |

### v2: glass, fills and text (#94)

From the v2 spec ([v2/README.md](v2/README.md) §2). v2 has no outline colour:
surfaces are glass with a hairline, states are white fills, text is white at fixed
opacities. The v1 colours above stay until their components move to v2 (#95–#101).
Values as `rgba` here; Theme.qml writes them `#AARRGGBB`.

| Token | Value | Notes |
|---|---|---|
| `glassFill` | `rgba(30,30,34,.72)` | Cards and the launcher, blurred behind by Hyprland. |
| `glassFillBar` | `rgba(30,30,34,.45)` | Bar pills. |
| `glassBorder` | white `.10` | 1 px hairline of cards, the launcher, the search field, the arc icon tag. |
| `glassBorderBar` | white `.14` | 1 px hairline of bar pills; the window border (#100). |
| `separator` | white `.08` | 1 px rules: card title, sections, launcher footer. |
| `fillTile` | white `.06` | Notification tiles. |
| `fillHover` | white `.08` | Row hover, search field, segmented track. |
| `fillControl` | white `.12` | Slider track, icon chip, row pressed, selected launcher row. |
| `fillSelected` | white `.18` | Selected segment, toggle off track. |
| `fillPressed` | white `.14` | Arc icon hover circle; the quick-settings segment hovered, pressed or with its card open. |
| `textPrimary` | white `.92` | Titles, labels, values. |
| `textSecondary` | white `.55` | Status, body, values, the date. |
| `textTertiary` | white `.45` | Section labels, ages, hints, footer, placeholder. |
| `accent` | `#6d9863` | Toggle on, active icon chip. The one colour (same value as `switchOn`). |
| `onFill` | `#1c1c20` | Icon on a capsule slider's white fill. |
| `shadowCard` | `0 12 32`, black `.40` | Cards (y offset, blur, colour). |
| `shadowLauncher` | `0 24 60`, black `.45` | Launcher card. |
| `shadowText` | `0 1 2`, black `.35` | Inactive status text and glyphs, on the bare wallpaper. |

---

## Stroke and radius

| Token | Value | Used by |
|---|---|---|
| `stroke` | `3` | All component outlines, the arc: one line weight everywhere, the regular bar's (Alex, #87; was 5 from the mockups). |
| `strokeFrame` | `6` | Hyprland window border (`general.border_size`). |
| `strokeDivider` | `1` | Card title rule. |
| `radiusPill` | `height / 2` | Elements **in the bar**: mail, quick-settings group, power, bar-scale slider. Also the launcher search field. Always fully round, never a fixed number. |
| `radiusCard` | `20` | Cards, popups, launcher card, **and every element inside a card** (rows, sliders, buttons, tiles); see the inner radius rule in components-extended.md. |
| `radiusSwitch` | `size / 2` | Switches are always circles, in the bar or in cards. |
| `radiusFrame` | `56` | Windows (`decoration.rounding`). |
| `radiusFramePower` | `4` | Window corner shape (`decoration.rounding_power`): 2 is a circular arc, higher is a boxier squircle whose curve starts later along the edge (Alex, #85; value by eye). |

---

## Spacing and layout

| Token | Value | Notes |
|---|---|---|
| `grid` | `8` | Every *new* gap, padding and offset is a multiple of 8. Component dimensions below are the measured mockup values and are kept as-is. |
| `gridCard` | `4` | v2: the grid inside cards (v2/README.md §1). #94. |
| `marginX` | `56` | Left/right distance from screen edge to the outermost bar element. |
| `marginBottom` | `40` | Screen bottom to the bottom of the bar pills. |
| `marginTop` | `24` | Screen top to the top of the workspace dots. |
| `gapBar` | `56` | Default horizontal gap between bar groups. |
| `gapsOut` | `16` | Hyprland `general.gaps_out`, all sides. The bar's surfaces reserve their own strip (layer-shell exclusive zone), so windows clear the dots and status only while the bar runs. Alex, #9 (88 / 24 took a quarter of the height at scale 1.6). |

### Component sizes

| Token | Value | Notes |
|---|---|---|
| `pillHeight` | `56` | Bar pills (mail, quick settings, power). Minimal active bar, agent decision #87 (was 76 from the mockup). |
| `pillWideWidth` | `192` | Quick-settings pill; "button with text". #87 (was 263). |
| `pillNarrowWidth` | `104` | Mail, power. #87 (was 147). |
| `searchHeight` | `76` | Launcher search field and the Wi-Fi password field (the bar pills' height until #87; kept for them). |
| `pillCompactHeight` | `38` | Buttons inside cards. |
| `pillCompactWidth` | `132` | Buttons inside cards. |
| `switchSize` | `76` | Outer ring diameter (bar scale). Inside: `switchGap`, then the disc (50 incl. `switchRing`, fill 40). |
| `switchCompactSize` | `44` | Switch inside cards. Inside: `switchCompactGap`, then a plain disc (24), no light ring. |
| `switchGap` | `10` | Gap between the outline and the disc, bar size. #87: was 8 with `stroke` 5; widened so the disc keeps its mockup size (50) with the thinner outline. |
| `switchCompactGap` | `7` | Same, compact size (measured 5 with `stroke` 5; #87 widened it so the disc stays 24). |
| `switchRing` | `5` | Light ring around the disc, bar size only (compact has none, per the mockup). |
| `sliderCompactHeight` | `38` | Slider inside cards (fill inset `sliderCompactInset`). |
| `sliderInset` | `8` | Bar-size slider: gap between the outline's inner edge and the fill. |
| `sliderCompactInset` | `5` | Same, in cards. The fill is always fully round (radius = half its height, 9 in cards). |
| `sliderValueWidth` | `48` | Value text column (`NN%`) right of a card slider. |
| `sliderGap` | `16` | Icon ↔ track ↔ value in a card slider (components-extended.png; cards.png measures 14). |
| `rowHeight` | `64` | List rows: networks, devices, outputs, power actions, launcher results. |
| `rowPadding` | `20` | Left/right padding inside a row's outline (measured from the stroke's inner edge; cards.png). |
| `rowGap` | `16` | Icon → label, and status → trailing element, in a row (measured 16–18; Alex, #7). |
| `rowSpacing` | `4` | Between rows in a list (pitch 68 in cards.png and context-launcher.png; measured, off-grid). |
| `rowCardInset` | `20` | Card's outer edge → a row's or tile's outer edge: rows and tiles draw past `cardPadding` (Alex, #5 / #7). |
| `tileHeight` | `88` | Profile tiles (power profile). |
| `tileGap` | `8` | Between profile tiles, and icon → label inside a tile (cards.png). |
| `badgeSize` | `24` | Unread badge height / min-width. #87 (was 32, with the smaller pills). |
| `badgePadding` | `8` | Badge digits ↔ edge, horizontally (components-extended.md). |
| `badgeRing` | `3` | (#87, was 5, with `stroke`) Ring in the colour behind the badge that cuts it out of its host's outline. |
| `badgeOffsetTop` | `8` | Badge top above its host pill's top (#87, was 10 measured). |
| `badgeOffsetRight` | `4` | Badge right edge past its host pill's right edge (#87, was 6 measured). |
| `searchPadding` | `28` | Search field: stroke's inner edge → search icon (measured 27.5). |
| `searchGap` | `16` | Search icon → input text. |
| `caretWidth` | `3` | Search field caret. |
| `caretHeight` | `28` | Search field caret. |
| `notificationGap` | `16` | Notification item content ↔ the 1 px rule between items, above and below (measured ≈ 14; grid). |
| `notificationLineGap` | `4` | App-name line → body (measured). |
| `notificationBodyLines` | `2` | Body lines before the ellipsis. |
| `notificationVisible` | `5` | Items shown in the notification card before it scrolls (cards.md "~5"). #24. |
| `notificationClearGap` | `24` | Last notification item → "Clear all" button (measured ≈ 26 in cards.png; grid). #24. |
| `iconEmpty` | `52` | Glyph of a card's empty state, in `outline` (cards.md: notifications, empty). #24. |
| `emptyStatePadding` | `32` | Above the empty-state glyph and below its text (measured 32 / 23 in cards.png; one value, grid). #24. |
| `emptyStateGap` | `16` | Empty-state glyph → text (measured). #24. |
| `launcherWidth` | `640` | App launcher card. |
| `lockClockY` | `0.35` | Lock screen: clock centre, as a fraction of the screen height. Agent decision #76 (no mockup; Alex approved designing from the tokens). |
| `lockGap` | `48` | Lock screen: clock → password field. Agent decision #76. |
| `launcherTop` | `0.24` | Launcher card top, as a fraction of the screen height (context-launcher.md: 260 at 1080p). #31. |
| `launcherHintGap` | `32` | Between the launcher footer's key hints (measured ≈ 33). Agent decision #31. |
| `pressedRing` | `40` | Ring around the icon whose card is open (context-volume-card.md), in `outlineInBar`. #23; #87 (was 52, fits the 56 pill). |
| `pressedRingStroke` | `3` | Its stroke (context-volume-card.md). #23. |
| `cardOffset` | `24` | Gap between a card's bottom and the bar pills it opened from. |
| `cardWidth` | `404` | Reference card from `components.png`; cards may grow, radius and stroke do not change. |
| `cardPadding` | `32` | Inner padding (rounded to grid; measured ≈ 27–35). List rows draw past it to `rowCardInset` 20 from the card's outer edge (cards.png; Alex, #5). |
| `cardDividerGap` | `16` | Title row → divider and divider → body (measured 20 / 16–24; Alex, #5). A body that needs more space adds it itself. |
| `cardRowsVisible` | `6` | List rows shown in a card before the list scrolls (Wi-Fi networks, Bluetooth devices; cards.md gives no limit, agent decision #27). |
| `cardLineGap` | `8` | Between stacked `fontSmall` lines in a card body (battery: capacity, cycles; measured pitch 27). #30. |
| `cardItemGap` | `20` | Between controls stacked in a card body: slider ↔ switch row ↔ slider (measured 20–21 in cards.png, volume and brightness). #25. |
| `cardSectionGap` | `24` | Above a section label in a card body ("Output"; measured ≈ 23). #25. |
| `cardLabelGap` | `12` | Section label → its rows (measured ≈ 11–12). #25. |
| `cardControlGap` | `16` | Between title-row controls, and between the title and the first control. |
| `dotSize` | `38` | Workspace dot diameter. |
| `dotPitch` | `94` | Center-to-center (gap 56). |
| `arcWidth` | `600` | Active arc chord, centered on screen. |
| `arcHeight` | `80` | Rise from chord ends to apex. |
| `arcBottom` | `120` | Active state: screen bottom → the arc's chord ends (stroke centre). Measured ≈ 118, grid. Agent decision #20. |
| `gapBatteryMail` | `72` | Active bar: battery's right edge → mail pill (bar-active.md "about 72"). Agent decision #20. |
| `gapPills` | `40` | Active bar: quick-settings pill → power pill. Agent decision #20; more air #87 (was 32). |
| `batteryLargeSegments` | `4` | Charge segments in the battery card's glyph (was also the active bar's large battery until #84). #20. |
| `arcIconOffset` | `56` | Arc stroke centre → launcher icon centre, along the arc's normal (bar-active.md "about 40 px above"; measured 42–66, grid). Alex confirmed, #21. |
| `arcIconStep` | `12` (degrees) | Angle between neighbouring launcher slots; the outer two sit at ±24° (measured). Alex confirmed, #21. |
| `arcIconLift` | `8` | Launcher icon hover lift along the arc's normal (bar-active.md). #21. |
| `arcPeekWidth` | `416` | Inactive state: visible width of the arc peeking up from the screen edge. |
| `batteryCard` | `112 × 52` | Battery card glyph (measured in cards.png). Agent decision #30. |
| `batteryCardGap` | `24` | Battery card: glyph → percentage and time (measured ≈ 22; grid). #30. |
| `batterySmall` | `68 × 28` | The bar battery in both states: inactive compact status and active bar (#84). |
| `chevronWidth` | `34` | Chevron in the inactive bar (the sheet draws it larger). |
| `chevronHeight` | `16` | |
| `chevronHoverLift` | `4` | Chevron moves up this much on hover (bar-inactive.md). |
| `chevronArcGap` | `10` | Inactive: chevron bottom → arc peek apex (outer edge); measured 10 (bar-inactive.md says "about 12"). (#18) |
| `reservedTop`, `reservedBottom` | derived | `marginTop` + `dotSize`, `statusBottom` + `batterySmallHeight`: the strips the bar surfaces reserve; full-screen shell windows (overlay, cards, launcher, lock preview) take them back with negative margins, because Quickshell 0.3.2 sends exclusive zone 0, not -1, for `ExclusionMode.Ignore`. (#83) |
| `statusBottom` | `34` | Inactive compact status: screen bottom → bottom of the battery; clock and Wi-Fi are centered on the battery. Measured. (#18) |
| `statusGap` | `24` | Between compact status items (clock, battery, Wi-Fi). (#18) |
| `batteryStroke` | `3` | Battery glyph outline, in `text`. Measured (small battery). (#18) |
| `batteryRadius` | `5` | Battery glyph body corners. (#18) |
| `batteryInset` | `4` | Outline's inner edge → charge segments. (#18) |
| `batterySegmentGap` | `3` | Between charge segments (each segment fully round). (#18) |
| `batterySegments` | `6` | Charge segments in the small battery; filled by sixths, rounded to the nearest, at least one above 0% (#18, #75). |
| `batteryNubWidth` | `3` | Battery nub, fully round, detached from the body. (#18) |
| `batteryNubHeight` | `8` | (#18) |
| `batteryNubGap` | `6` | Body → nub. Body width = battery width − gap − nub. (#18) |

---

## Typography

| Token | Value | Notes |
|---|---|---|
| `fontFamily` | `JetBrains Mono Nerd Font` | Single family for everything. |
| `fontClockLarge` | `48` | Active-state clock (centered under the arc). #87 (was 64). |
| `fontClockLock` | `64` | Lock screen clock (the large clock's size until #87; kept for the lock screen). |
| `fontClockSmall` | `36` | Inactive compact status clock. |
| `fontTitle` | `32` | Card titles. |
| `fontLabel` | `18` | Labels, list rows, notification app name. |
| `fontSearch` | `22` | Launcher search input. |
| `fontSmall` | `15` | `textMuted` lines: notification body, status, sub-labels. |
| `fontTiny` | `14` | Ages, tile labels, key hints. |
| `fontBadge` | `14`, bold | Badge digits; the only bold text. #87 (was 16). |
| `fontWeight` | `Regular` | Everything except badge digits. |

### v2 type (#94)

v2 uses four weights of the same family ([v2/README.md](v2/README.md) §2). The
v2 clock sizes (44 active, 15 inactive) change `fontClockLarge` / `fontClockSmall`
in #97 / #98.

| Token | Value | Notes |
|---|---|---|
| `fontCaption` | `11` | Section labels (600, uppercase), ages, the arc icon tag, the launcher footer. |
| `fontBody` | `12` | Status, body, values, text buttons and segments (500), the date. |
| `fontRow` | `13` | Row labels, notification app (600), pill text. |
| `fontEmphasis` | `14` | Card titles (600), launcher result names (500 when selected). |
| `fontInput` | `18` | Launcher search input. |
| `fontWeightLight` | `300` | The active clock. |
| `fontWeightMedium` | `500` | Inactive clock, buttons, segments, the selected launcher result. |
| `fontWeightSemiBold` | `600` | Card titles, section labels, notification app names. |

> The mockups were drawn in a proportional font. Mono glyphs are wider, so check the
> clock and card titles against the mockups once implemented and adjust size, not
> family.

---

## Icons

| Token | Value | Notes |
|---|---|---|
| `iconSet` | Lucide (SVG, bundled in `shell/assets/icons/`) | |
| `iconStroke` | `2` | Lucide units (24-unit viewbox). Exception: component glyphs (hamburger, window controls) render at `stroke` (3 px), i.e. Lucide stroke `stroke × 24 / size` (Alex, #3). |
| `iconLauncher` | `40` | Icons on the arc. #87 (was 52). |
| `iconBar` | `44` | Compact status (Wi-Fi). |
| `iconPill` | `28` | Icons in the active bar's pills: quick settings, mail, power. #87 (was `iconBar` 44). |
| `iconCard` | `32` | Window controls, hamburger, slider icons, search icon. |
| `iconRow` | `28` | Icons in list rows, notification items, profile tiles, compact pills. |

Icons are colored `text`. The chevron, hamburger and window-control glyphs in
`components.png` are drawn in `outline` (they are component parts, not content).

Lucide names used so far: `globe`, `terminal`, `folder`, `music`, `settings`,
`bluetooth`, `wifi`, `volume-2`, `sun`, `power`, `mail`, `battery`,
`battery-charging`, `chevron-up`, `chevron-down`, `menu`, `square`, `minus`, `x`,
`search`, `lock`, `log-out`, `moon`, `rotate-cw`, `headphones`, `speaker`, `keyboard`,
`smartphone`, `download`, `leaf`, `scale`, `zap`, `wifi-high`, `wifi-low`,
`wifi-zero`, `wifi-off` (#18: Wi-Fi signal level and disconnected). `bluetooth-off`,
`volume-x` (#22: quick-settings off / muted states). `mouse`, `laptop` (#28: Bluetooth
device kinds).

---

## Motion

| Token | Value | Notes |
|---|---|---|
| `durFast` | `150` ms | Hovers, presses, switch toggles. |
| `durNormal` | `250` ms | Opening/closing cards, state changes. |
| `durMax` | `350` ms | Hard ceiling. Nothing takes longer, ever. |
| `arcIconDelay` | `60` ms | Open: delay before the first launcher icon rises (bar-active.md step 3). #21. |
| `stagger` | `30` ms | Delay between items in a sequence (arc icons, list items). |
| `durClose` | `200` ms | v2: closing the active state, all steps together (v2/README.md §5). #94. |
| `caretBlink` | `500` ms | Caret on/off step (a blink, not an animation). `reducedMotion`: 0, a steady caret. |
| `easeEnter` | `Easing.OutBack`, overshoot `1.2` | Anything appearing, growing or moving into place. |
| `easeExit` | `Easing.OutCubic` | Anything disappearing, shrinking or fading. |
| `reducedMotion` | `false` | When `true`, every duration above is treated as `0`. Components read durations through Theme so this works everywhere. |

`Easing.Linear` is not allowed (rule 1.3).

### States

| Token | Value | Notes |
|---|---|---|
| `scaleHover` | `1.06` | Pill content on hover (`durFast`, `easeEnter`). |
| `scalePress` | `0.96` | Whole Pill on press (`durFast`, `easeExit`, back with `easeEnter`). |
| `scaleHoverGlyph` | `1.1` | IconButton glyph on hover (`durFast`, `easeEnter`). |
| `scaleCardOpen` | `0.92` | Card open: scale from this to 1 (`durNormal`, `easeEnter`); close reverses with `easeExit`. |
| `scaleToggle` | `0.8` | Switch disc dip on toggle: down with `easeExit`, back with `easeEnter`, `durFast` in total. |
| `scaleBadgePop` | `1.15` | Badge count change: 1 → this (`easeEnter`) → 1 (`easeExit`), `durFast` in total. |
| `opacityDisabled` | `0.4` | Content of a disabled component; the outline is unchanged. |
| `opacityHover` | `0.5` | Outline of a hovered, non-selected list row or profile tile (`durFast`). |
| `barSlide` | `16` | Active bar elements fade in and slide up from this far below (bar-active.md step 4). #20. |
| `notificationSlide` | `16` | A new notification slides in from this far above (`durNormal`, `easeEnter`). |

### Input

| Token | Value | Notes |
|---|---|---|
| `scrollStep` | `0.05` | One scroll step on a 0–1 value: ±5 percentage points, clamped (sliders; quick-settings volume / brightness, design doc §3.3). One wheel notch = 120 units of `angleDelta`; smaller deltas add up. |

### Hyprland equivalents

Hyprland `speed` is in deciseconds (1 = 100 ms). Sizes (`strokeFrame`, `radiusFrame`,
`gapsOut`) are divided by the monitor scale and rounded, so windows match the mockups
1:1 like the shell (#62; on scale 1.6: border 4, rounding 35, gaps 10).

| Token | Hyprland |
|---|---|
| `easeEnter` | curve `satsuma_enter`, bezier `0.34, 1.56, 0.64, 1` |
| `easeExit` | curve `satsuma_exit`, bezier `0.33, 1, 0.68, 1` (cubic ease-out) |
| `durFast` / `durNormal` / `durMax` | speed `1.5` / `2.5` / `3.5` |
| `gapsOut` | `general.gaps_out` `16` through `px()` (all sides) |
| `scaleCardOpen` | window `popin 92%` (windows open/close like cards; agent decision #9, Alex to confirm) |
