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
| `switchOff` | `#986363` | The battery-low colour (v1 OFF fill; `batteryLow` aliases it). |
| `switchNeutral` | `#d9d9d9` | The badge fill until #98 retires it. |
| `dotActive` | white `.92` | Current workspace: the capsule (v2, #97; was `#d9d9d9`). |
| `dotInactive` | white `.40` | Other occupied workspace dots (v2, #97; was `#575757`). |
| `batteryLow` | → `switchOff` | Battery below 15%. Alias, not a new color. |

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
| `accent` | `#6d9863` | Toggle on, active icon chip. The one colour. |
| `onFill` | `#1c1c20` | Icon on a capsule slider's white fill. |
| `shadowCard` | `0 12 32`, black `.40` | Cards (y offset, blur, colour). |
| `shadowLauncher` | `0 24 60`, black `.45` | Launcher card. |
| `shadowText` | `0 1 2`, black `.35` | Inactive status text and glyphs, on the bare wallpaper. |

---

## Stroke and radius

| Token | Value | Used by |
|---|---|---|
| `stroke` | `3` | All v1 component outlines (the arc has `arcStroke` since #97): one line weight everywhere, the regular bar's (Alex, #87; was 5 from the mockups). |
| `strokeFrame` | `6` | Hyprland window border (`general.border_size`). |
| `strokeDivider` | `1` | Card title rule. |
| `radiusPill` | `height / 2` | Elements **in the bar**: mail, quick-settings group, power, bar-scale slider. Also the launcher search field. Always fully round, never a fixed number. |
| `radiusCard` | `16` | Cards and popups (v2, #95; was 20). The launcher is built on Card, so it is 16 until #99 gives it its own 20. Elements inside a card have their own v2 radii (rows `radiusRow`, tiles `radiusTile`…). |
| `radiusSwitch` | `size / 2` | Toggles are always fully round. |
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
| `marginTop` | `20` | Screen top to the top of the workspace dots (v2, #97; was 24). |
| `gapBar` | `56` | Default horizontal gap between bar groups. |
| `gapsOut` | `16` | Hyprland `general.gaps_out`, all sides. The bar's surfaces reserve their own strip (layer-shell exclusive zone), so windows clear the dots and status only while the bar runs. Alex, #9 (88 / 24 took a quarter of the height at scale 1.6). |

### Component sizes

| Token | Value | Notes |
|---|---|---|
| `pillHeight` | `56` | Bar pills (mail, quick settings, power). Minimal active bar, agent decision #87 (was 76 from the mockup). |
| `pillWideWidth` | `192` | Quick-settings pill; "button with text". #87 (was 263). |
| `pillNarrowWidth` | `104` | Mail, power. #87 (was 147). |
| `searchHeight` | `44` | Search field: the launcher's and the Wi-Fi password field (v2, #95; was 76). |
| `pillCompactHeight` | `38` | Buttons inside cards. |
| `pillCompactWidth` | `132` | Buttons inside cards. |
| `sliderValueWidth` | `34` | Value column (`NN%`) right of a capsule slider (v2, #95; was 48). |
| `sliderGap` | `8` | Capsule slider track → value column (v2, #95; was 16). |
| `rowHeight` | `32` | List rows: networks, devices, outputs, power actions (v2, #95; was 64). The launcher's rows become 40 in #99 (32 until then). |
| `rowPadding` | `8` | Left/right padding inside a row (v2, #95; was 20). |
| `rowGap` | `10` | Icon → label → status → trailing element → check in a row; notification chip → text (v2, #95; was 16). |
| `rowSpacing` | `2` | Between rows in a list (v2, #95; was 4). |
| `rowCardInset` | `8` | Card's outer edge → a row's outer edge: rows draw 8 past `cardPadding`, so their text lines up with the title (v2, #95; was 20). |
| `badgeSize` | `24` | Unread badge height / min-width. #87 (was 32, with the smaller pills). |
| `badgePadding` | `8` | Badge digits ↔ edge, horizontally (components-extended.md). |
| `badgeRing` | `3` | (#87, was 5, with `stroke`) Ring in the colour behind the badge that cuts it out of its host's outline. |
| `badgeOffsetTop` | `8` | Badge top above its host pill's top (#87, was 10 measured). |
| `badgeOffsetRight` | `4` | Badge right edge past its host pill's right edge (#87, was 6 measured). |
| `searchPadding` | `16` | Search field: edge → icon, and input → edge (v2, #95; was 28). |
| `searchGap` | `10` | Search icon → input text (v2, #95; was 16). |
| `caretWidth` | `2` | Search field caret (v2, #95; was 3). |
| `caretHeight` | `20` | Search field caret, for `fontInput` 18 (v2, #95; was 28). |
| `notificationLineGap` | `4` | App-name line → body (measured). |
| `notificationBodyLines` | `2` | Body lines before the ellipsis. |
| `notificationVisible` | `5` | Items shown in the notification card before it scrolls (cards.md "~5"). #24. |
| `iconEmpty` | `24` | Glyph of a card's empty state (Lucide `bell` for notifications), `textTertiary` (v2, #96; was 52). |
| `emptyStatePadding` | `28` | Above the empty-state glyph and below its text (v2 cards.png, #96; was 32). |
| `emptyStateGap` | `10` | Empty-state glyph → text (v2, #96; was 16). |
| `launcherWidth` | `640` | App launcher card. |
| `lockClockY` | `0.35` | Lock screen: clock centre, as a fraction of the screen height. Agent decision #76 (no mockup; Alex approved designing from the tokens). |
| `lockGap` | `48` | Lock screen: clock → password field. Agent decision #76. |
| `launcherTop` | `0.24` | Launcher card top, as a fraction of the screen height (context-launcher.md: 260 at 1080p). #31. |
| `launcherHintGap` | `32` | Between the launcher footer's key hints (measured ≈ 33). Agent decision #31. |
| `pressedRing` | `40` | Ring around the icon whose card is open (context-volume-card.md), in `outlineInBar`. #23; #87 (was 52, fits the 56 pill). |
| `pressedRingStroke` | `3` | Its stroke (context-volume-card.md). #23. |
| `cardOffset` | `12` | Gap between a card's bottom and the bar pills it opened from (v2 spec §7, #96; was 24). |
| `cardWidth` | `320` | Card width (v2, #95; was 404). Cards may grow; radius and border don't change. |
| `cardPadding` | `16` | Inner padding (v2, #95; was 32). List rows draw past it to `rowCardInset` from the card's edge. |
| `cardDividerGap` | `10` | Title row → separator and separator → body (v2, #95; was 16). |
| `cardRowsVisible` | `6` | List rows shown in a card before the list scrolls (Wi-Fi networks, Bluetooth devices; cards.md gives no limit, agent decision #27). |
| `cardLineGap` | `6` | Between stacked `fontBody` lines in a card body (battery: maximum capacity → meter → capacity → cycles; v2, #96; was 8). |
| `cardItemGap` | `8` | Between controls stacked in a card body: slider ↔ toggle row ↔ slider ↔ hint (v2 cards.png, #96; was 20). |
| `cardSectionGap` | `12` | Above and below a section separator in a card body, and above a section label that follows rows (Wi-Fi "OTHER NETWORKS") (v2, #96; was 24). |
| `cardLabelGap` | `4` | Section label → its rows or lines (v2, #96; was 12). |
| `cardControlGap` | `8` | Between title-row items (trailing item, toggle, close `x`), and between the title and the first of them (v2, #95; was 16). |
| `dotSize` | `8` | Workspace dot diameter, and the capsule's height (v2, #97; was 38). |
| `dotPitch` | `16` | Dot to dot: 8 + gap 8 (v2, #97; was 94). |
| `dotActiveWidth` | `24` | The current workspace's capsule; its width animates (durNormal). |
| `arcWidth` | `600` | Active arc chord, centered on screen. |
| `arcHeight` | `80` | Rise from chord ends to apex. |
| `arcBottom` | `120` | Active state: screen bottom → the arc's chord ends (stroke centre). Measured ≈ 118, grid. Agent decision #20. |
| `gapBatteryMail` | `72` | Active bar: battery's right edge → mail pill (bar-active.md "about 72"). Agent decision #20. |
| `gapPills` | `40` | Active bar: quick-settings pill → power pill. Agent decision #20; more air #87 (was 32). |
| `arcIconOffset` | `56` | Arc stroke centre → launcher icon centre, along the arc's normal (bar-active.md "about 40 px above"; measured 42–66, grid). Alex confirmed, #21. |
| `arcIconStep` | `12` (degrees) | Angle between neighbouring launcher slots; the outer two sit at ±24° (measured). Alex confirmed, #21. |
| `arcIconLift` | `8` | Launcher icon hover lift along the arc's normal (bar-active.md). #21. |
| `arcStroke` | `2` | The arc's stroke, peek and active (v2, #97; was `stroke`). |
| `arcPeekChord` / `arcPeekRise` | `160` / `12` | Inactive arc peek (v2 spec §3). |
| `arcPeekBaseline` | `16` | Screen bottom → the peek's chord ends (y 1064): it floats above the edge. |
| `arcPeekColor` | white `.55` | Resting peek. |
| `arcPeekHoverChord` / `arcPeekHoverRise` | `200` / `16` | The peek while hovered (durFast, OutBack). |
| `arcPeekHoverColor` | white `.80` | The peek while hovered. |
| `arcPeekHitWidth` × `arcPeekHitHeight` | `240 × 56` | The peek's hover and click area, on the screen edge. |
| `batteryCard` | `32 × 16` | Battery card glyph body, without the nub (v2 cards.png, #96; was 112 × 52). |
| `batteryCardGap` | `12` | Battery card: glyph (nub) → time text (v2, #96; was 24). |
| `batteryCardStroke` | `1` | Card glyph outline, `textPrimary`. |
| `batteryCardInset` | `2` | Outline's inner edge → the one fill bar (the bar's radius is `batteryCardRadius − batteryCardInset`). |
| `batteryCardRadius` | `4` | Card glyph body. |
| `batteryCardNub` | `2 × 6`, gap `2` | Card glyph nub (`batteryCardNubWidth`, `batteryCardNubHeight`, `batteryCardNubGap`), fully round. |
| `cardControlRowHeight` | `28` | A label + control row in a card body ("Mute", "Night mode"). |
| `rowGroupGap` | `6` | Above and below a separator between row groups in one list (power: Log out / Suspend). |
| `batterySmall` | `68 × 28` | The battery's place in the v1 active bar (#84); the v2 status glyph scales up to it there until #98. |
| `chevronWidth` | `14` | Chevron above the arc peek (v2, #97; was 34). |
| `chevronHeight` | `6` | (v2, #97; was 16). |
| `chevronStroke` | `1.75` | Chevron stroke (v2). |
| `chevronColor` | white `.70` | Chevron (v2). |
| `chevronHoverLift` | `4` | The chevron lifts this much while the peek is hovered, as far as the peek's apex rises. |
| `chevronArcGap` | `8` | Chevron bottom → the resting peek's apex (outer edge) (v2, #97; was 10). |
| `reservedTop`, `reservedBottom` | derived | `marginTop` + `dotSize` (28), `statusBottom` + `statusHeight` (64): the strips the bar surfaces reserve, and the negative margins full-screen shell windows use to cover them (#83). |
| `statusX` | `32` | Screen left → the inactive status row (v2, #97). |
| `statusBottom` | `28` | Screen bottom → bottom of the inactive status row, the active pills' row (v2, #97; was 34). |
| `statusHeight` | `36` | Inactive status row; items centred in it. |
| `statusGap` | `14` | Between status items (clock, battery, bolt, Wi-Fi) (v2, #97; was 24). |
| `iconStatus` | `15` | Bolt and Wi-Fi glyphs in the inactive status. |
| `batteryBar` | `22 × 11` | Status battery glyph body, without the nub (`BatteryIcon.qml`, one fill bar; v2, #97). |
| `batteryBarStroke` / `batteryBarInset` / `batteryBarRadius` | `1.5` / `1.5` / `3` | Status battery outline, outline → fill bar, corners. |
| `batteryBarNub` | `1.5 × 4`, gap `1` | Status battery nub (`batteryBarNubWidth`, `batteryBarNubHeight`, `batteryBarNubGap`). |

---

## Typography

| Token | Value | Notes |
|---|---|---|
| `fontFamily` | `JetBrains Mono Nerd Font` | Single family for everything. |
| `fontClockLarge` | `48` | Active-state clock (centered under the arc). #87 (was 64). |
| `fontClockLock` | `64` | Lock screen clock (the large clock's size until #87; kept for the lock screen). |
| `fontClockSmall` | `15` | Inactive status clock, `fontWeightMedium` (v2, #97; was 36). |
| `fontTitle` | `32` | Card titles. |
| `fontLabel` | `18` | Labels, list rows, notification app name. |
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

### v2 card components (#95)

Sizes and fills of the v2 card components ([v2/README.md](v2/README.md) §6).

| Token | Value | Notes |
|---|---|---|
| `cardTitleHeight` | `24` | Card title row (taller content grows it). |
| `radiusRow` | `8` | List rows, the row cursor, a search field inside a card. |
| `radiusTile` | `12` | Notification tiles. |
| `radiusButton` | `6` | Text buttons. |
| `radiusChip` | `7` | App chips (notification tiles, launcher rows): plain rounded corners, no squircle (Alex confirmed, #93). |
| `radiusSegmentTrack` / `radiusSegment` | `8` / `6` | Segmented control track / selected segment. |
| `toggleWidth` × `toggleHeight` | `30 × 18` | Toggle track, fully round. |
| `toggleKnob` | `14` | Toggle knob; travels `toggleWidth − toggleKnob − 2 × toggleInset` = 12 (durFast, easeEnter). |
| `toggleInset` | `2` | Track edge → knob. |
| `toggleKnobColor` | `#ffffff` | Knob. |
| `toggleShadow` | `0 1 3`, black `.35` | Knob shadow (y, blur, colour). |
| `buttonHeight` | `24` | Text button. |
| `buttonPadding` | `10` | Text button, left and right. |
| `fillButton` / `fillButtonHover` / `fillButtonPressed` | white `.10` / `.16` / `.22` | Text button fills. |
| `sliderHeight` | `26` | Capsule slider, fully round. |
| `sliderFill` | white `.88` | Capsule slider fill (track `fillControl`). |
| `sliderIconInset` | `8` | Fill's left end → its icon. |
| `iconSlider` | `14` | Icon inside the capsule slider, in `onFill`. |
| `meterHeight` | `4` | Meter, fully round (track `fillControl`). |
| `meterFill` | white `.85` | Meter fill. |
| `segmentedHeight` | `28` | Segmented control. |
| `segmentedPadding` | `2` | Track edge → segments. |
| `segmentShadow` | `0 1 2`, black `.30` | Selected segment (y, blur, colour). |
| `opacityUnselected` | `0.75` | Unselected segment labels. |
| `chipSize` / `iconChip` | `24` / `14` | Icon chip (networks, devices) and its icon. |
| `appChipSize` / `iconAppChip` | `28` / `16` | App chip of a notification tile and its icon. |
| `tilePaddingV` / `tilePaddingH` | `10` / `12` | Notification tile padding. |
| `notificationTileGap` | `6` | Between notification tiles. |
| `iconSearch` | `18` | Search field glyph, in `iconMuted`. |
| `iconMuted` | white `.60` | The search field's glyph. |
| `iconClose` | `14` | Close `x` of a card, dismiss `x` of a tile, in `textSecondary`. |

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
| `iconRow` | `14` | Plain icons in list rows, the check, trailing icons (lock), compact pills (v2, #95; was 28). |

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
| `scaleBadgePop` | `1.15` | Badge count change: 1 → this (`easeEnter`) → 1 (`easeExit`), `durFast` in total. |
| `opacityDisabled` | `0.4` | Content of a disabled component; the outline is unchanged. |
| `opacityHover` | `0.5` | v1: outline of a hovered, non-selected list row (v2 rows use `fillHover`). |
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
