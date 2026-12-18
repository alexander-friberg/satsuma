# Design tokens

The single source of truth for every color, size, font and timing in Satsuma.
`shell/theme/Theme.qml` mirrors this file one-to-one, and the Hyprland Lua config
takes its values from here too. If a value is not in this file, it does not exist
yet: add it here first (and note it in the devlog), then use it.

All sizes are **px at 1920×1080**, one design px = one logical px: the shell grows with the monitor's scale (design doc §1.5, #113; one physical px from #20 to #113). The Hyprland window frame is the exception: its sizes are physical px (`px()`, #62).
Values were measured from the mockups in this folder.

> Qt color note: QML writes alpha first, `#AARRGGBB`. Hyprland writes `rgba(RRGGBBAA)`.

---

## Color

### Outline (v1 rule 1.2: one outline color)

> v1. v2 has no outline colour (design doc §1.2, #94); these stay until the last
> v1 component moves to v2 (#95–#101).

| Token | Value | Notes |
|---|---|---|
| `outline` | `#909090` | Every v1 component outline. The inactive window border is the same grey (`frameInactive`, #128). |
| `outlineInBar` | `#d9909090` | Same color at 85% opacity, used over the bar's dark scrim (reads ≈ `#7f8081` / `#8a8a8b` in the mockup). |

Components have **no accent outline**. The cream frame in `bar-inactive.png` (`#ccc6a5`) is
retired. Since #128 the window frame is a hairline in
`accent` (active) or `frameInactive`.

### Surfaces

| Token | Value | Notes |
|---|---|---|
| `surface` | `#2d2d2d` | Fill for cards, popups and the launcher card. |
| `scrim` | `#0f0f12` | v1 bar gradient's bottom stop; the lock screen's opaque base under the wallpaper (kept in #101: the lock surface needs an opaque colour, and v2 has none). The v2 active backdrop uses `scrimBar`. |
| `scrimHeight` | `280` | Height of the active-state bottom gradient (v2 spec §4, #98; was 240). |
| `scrimBar` | black `.55` | Bottom stop of the active-state gradient (transparent → `scrimBar`) (v2, #98). |
| `wallpaperDim` | black `.38` | Laid over the blurred wallpaper in the active state: "dimmed to 62 %" (v2 spec §4, agent decision there; #98; was .40). |

### Content (color lives only *inside* components)

| Token | Value | Notes |
|---|---|---|
| `text` | `#ffffff` | All text and icons. |
| `textMuted` | `#a6a6a6` | Secondary text: timestamps, notification bodies, status ("connected"), placeholders, hints. 5.7:1 on `surface`. Not an outline color. |
| `switchOff` | `#986363` | The battery-low colour (v1 OFF fill; `batteryLow` aliases it). |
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
| `glassBorderBar` | white `.14` | 1 px hairline of bar pills (the window border too, from #100 to #128). |
| `frameInactive` | `#909090` | Inactive window border (Alex, theme-sync spec, #128). The active one is `accent`. |
| `separator` | white `.08` | 1 px rules: card title, sections, launcher footer. |
| `fillTile` | white `.06` | Notification tiles. |
| `fillHover` | white `.08` | Row hover, search field, segmented track. |
| `fillControl` | white `.12` | Slider track, icon chip, row pressed, selected launcher row. |
| `fillSelected` | white `.18` | Selected segment, toggle off track. |
| `fillPressed` | white `.14` | Arc icon hover circle; the quick-settings segment hovered, pressed or with its card open. |
| `textPrimary` | white `.92` | Titles, labels, values. |
| `textSecondary` | white `.55` | Status, body, values, the date. |
| `textTertiary` | white `.45` | Section labels, ages, hints, footer, placeholder. |
| `accent` | `#6d9863`, dynamic | Toggle on, active icon chip, the active window border (#128). The one colour. The value is the default; with a theme-sync palette it is that palette's `primary` (#125; `Config.accent`, read live from `~/.cache/satsuma/theme/palette.json`). |
| `textOnAccent` | `#0f380d`, dynamic | Marks on `accent`: the toggle's knob when on, the active chip's icon. The palette's `on_primary` (at least 4.5:1); the default is the one matugen makes for `#6d9863` (#125; white is only about 1.7:1 on tonal-spot accents). |
| `onFill` | `#1c1c20` | Icon on a capsule slider's white fill; the charging bolt over the battery's fill bar (#114). |
| `shadowCard` | `0 12 32`, black `.40` | Cards (y offset, blur, colour). |
| `shadowLauncher` | `0 24 60`, black `.45` | Launcher card. |
| `shadowText` | `0 1 2`, black `.35` | Inactive status text and glyphs, on the bare wallpaper. |

---

## Stroke and radius

| Token | Value | Used by |
|---|---|---|
| `stroke` | `3` | All v1 component outlines (the arc has `arcStroke` since #97): one line weight everywhere, the regular bar's (Alex, #87; was 5 from the mockups). |
| `strokeFrame` | `1` | Hyprland window border (`general.border_size`), a hairline in `accent` / `frameInactive` (#128; `glassBorderBar` from #100; 6 in `outline` before). Never below 1 after scaling. |
| `strokeDivider` | `1` | Card title rule. |
| `radiusPill` | `height / 2` | Elements **in the bar**: mail, quick-settings group, power, bar-scale slider. Also the launcher search field. Always fully round, never a fixed number. |
| `radiusCard` | `16` | Cards and popups (v2, #95; was 20). The launcher has its own `radiusLauncher` 20 (#99). Elements inside a card have their own v2 radii (rows `radiusRow`, tiles `radiusTile`…). |
| `radiusSwitch` | `size / 2` | Toggles are always fully round. |
| `radiusFrame` | `10` | Windows (`decoration.rounding`; 56 until #109). |
| `radiusFramePower` | `4` | Window corner shape (`decoration.rounding_power`): 2 is a circular arc, higher is a boxier squircle whose curve starts later along the edge (Alex, #85; value by eye). |

---

## Spacing and layout

| Token | Value | Notes |
|---|---|---|
| `grid` | `8` | Every *new* gap, padding and offset is a multiple of 8. Component dimensions below are the measured mockup values and are kept as-is. |
| `gridCard` | `4` | v2: the grid inside cards (v2/README.md §1). #94. |
| `marginX` | `32` | Screen edge → the outermost active pills; cards clamp to it too (v2, #98; was 56). |
| `marginTop` | `20` | With `dotSize` it makes `reservedTop`. The dots themselves are centred between the screen edge and the window frame (#146) (v2, #97; was 24). |
| `gapBar` | `56` | Default horizontal gap between bar groups. |
| `gapsOut` | `16` | Hyprland `general.gaps_out`, all sides. The bar's surfaces reserve their own strip (layer-shell exclusive zone), so windows clear the dots and status only while the bar runs. Alex, #9 (88 / 24 took a quarter of the height at scale 1.6). |

### Component sizes

| Token | Value | Notes |
|---|---|---|
| `pillHeight` | `36` | v2 bar pills; their row has its top at y 1016, its bottom `statusBottom` 28 above the edge (#98; was 56). |
| `pillBatteryWidth` / `pillMailWidth` / `pillQuickWidth` / `pillPowerWidth` | `80` / `56` / `152` / `44` | The four v2 pills (#98). |
| `radiusBarPill` | `10` | v2 bar pills. |
| `pillIconStroke` | `1.75` | Icons in the bar pills (`iconPill` 16). |
| `pillContentGap` | `6` | Icon → text in a pill (battery glyph → %, mail → count; measured 6–8). |
| `quickSegmentWidth` × `quickSegmentHeight` | `36 × 28` | Quick-settings segments, side by side. |
| `quickPadding` | `4` | Quick-settings pill edge → segments (v2 spec: agent decision). |
| `radiusQuickSegment` | `7` | A lit segment's `fillPressed` plate (hovered, pressed, or its card open; replaces the v1 pressed ring). |
| `searchHeight` | `44` | Search field: the launcher's and the Wi-Fi password field (v2, #95; was 76). |
| `sliderValueWidth` | `34` | Value column (`NN%`) right of a capsule slider (v2, #95; was 48). |
| `sliderGap` | `8` | Capsule slider track → value column (v2, #95; was 16). |
| `rowHeight` | `32` | List rows: networks, devices, outputs, power actions (v2, #95; was 64). The launcher's result rows are `resultRowHeight` 40 (#99). |
| `rowPadding` | `8` | Left/right padding inside a row (v2, #95; was 20). |
| `rowGap` | `10` | Icon → label → status → trailing element → check in a row; notification chip → text (v2, #95; was 16). |
| `rowSpacing` | `2` | Between rows in a list (v2, #95; was 4). |
| `rowCardInset` | `8` | Card's outer edge → a row's outer edge: rows draw 8 past `cardPadding`, so their text lines up with the title (v2, #95; was 20). |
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
| `lockGap` | `48` | Lock screen: date → password field (#101; clock → field until then). Agent decision #76. |
| `launcherTop` | `0.22` | Launcher card top, as a fraction of the screen height (240 at 1080p) (v2 spec §8, #99; was 0.24). |
| `launcherHintGap` | `16` | Between the launcher footer's key hints (v2 context-launcher.png, measured ≈ 16; #99, was 32). |
| `radiusLauncher` | `20` | The launcher card (v2 spec §8, #99). |
| `launcherPadding` | `12` | The launcher card's padding. |
| `launcherLabelTop` / `launcherLabelLeft` / `launcherLabelBottom` | `14` / `8` / `6` | The `APPLICATIONS` label's margins. |
| `launcherFooterGap` | `10` | Above and below the separator over the launcher footer (measured). |
| `resultRowHeight` | `40` | Launcher result rows. |
| `radiusResultRow` | `10` | Launcher result rows and their cursor plate. |
| `resultRowGap` | `12` | Chip → name → kind → `↵` in a result row. |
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
| `arcWidth` | `560` | Active arc chord, centred (x 680–1240) (v2, #98; was 600). |
| `arcHeight` | `70` | Active arc rise (v2, #98; was 80). |
| `arcBottom` | `80` | Active state: screen bottom → the arc's chord ends (stroke centre), y 1000 (v2, #98; was 120). |
| `arcColor` | white `.45` | The active arc (v2, #98; was `outlineInBar`). |
| `gapPills` | `8` | Between neighbouring active pills (v2, #98; was 40). |
| `arcIconOffset` | `38` | Launcher icon centre above the arc, measured vertically at the icon's x (v2, #98; was 56 along the normal). |
| `arcIconSpacing` | `120` | Launcher icons' centres in x (equal steps: 720…1200) (v2, #98; replaces the v1 angle step). |
| `arcIconRise` | `12` | Launcher icons rise this far along the arc as they fade in. |
| `arcIconHit` | `48` | Launcher icon hit area and hover circle (`fillPressed`). |
| `launcherIconStroke` | `1.5` | Launcher icons' stroke (`iconLauncher` 24). |
| `nameTagHeight` / `nameTagPadding` / `nameTagGap` / `radiusNameTag` | `22` / `8` / `8` / `4` | The hovered app's name tag: `glassFill` chip with a `glassBorder` hairline, `fontCaption` text, `nameTagGap` above the hover circle. |
| `clockBaselineBottom` / `dateBaselineBottom` | `88` / `64` | Active clock and date baselines above the screen bottom (measured y 992.5 and 1016 on v2/bar-active.png; the spec's "top at y 950" is the text box). |
| `arcStroke` | `2` | The arc's stroke, peek and active (v2, #97; was `stroke`). |
| `arcPeekChord` / `arcPeekRise` | `160` / `12` | Inactive arc peek (v2 spec §3). |
| `arcPeekBaseline` | `16` | Screen bottom → the peek's chord ends (y 1064): it floats above the edge. |
| `arcPeekColor` | white `.55` | Resting peek. |
| `arcPeekHoverChord` / `arcPeekHoverRise` | `200` / `16` | The peek while hovered (durFast, OutBack). |
| `arcPeekHoverColor` | white `.80` | The peek while hovered. |
| `arcPeekHitWidth` × `arcPeekHitHeight` | `240 × 48` | The peek's hover and click area, on the screen edge. As high as `reservedBottom`, so it never covers a window (#148; was 56). |
| `batteryCard` | `32 × 16` | Battery card glyph body, without the nub (v2 cards.png, #96; was 112 × 52). |
| `batteryCardGap` | `12` | Battery card: glyph (nub) → time text (v2, #96; was 24). |
| `batteryCardStroke` | `1` | Card glyph outline, `textPrimary`. |
| `batteryCardInset` | `2` | Outline's inner edge → the one fill bar (the bar's radius is `batteryCardRadius − batteryCardInset`). |
| `batteryCardRadius` | `4` | Card glyph body. |
| `batteryCardNub` | `2 × 6`, gap `2` | Card glyph nub (`batteryCardNubWidth`, `batteryCardNubHeight`, `batteryCardNubGap`), fully round. |
| `batteryCardBolt` | `13` | Card glyph: the charging bolt's icon size, centred on the body (#114; agent decision: the drawn bolt, 20/24 of it, fits inside the outline). |
| `cardControlRowHeight` | `28` | A label + control row in a card body ("Mute", "Night mode"). |
| `rowGroupGap` | `6` | Above and below a separator between row groups in one list (power: Log out / Suspend). |
| `chevronWidth` | `14` | Chevron above the arc peek (v2, #97; was 34). |
| `chevronHeight` | `6` | (v2, #97; was 16). |
| `chevronStroke` | `1.75` | Chevron stroke (v2). |
| `chevronColor` | white `.70` | Chevron (v2). |
| `chevronHoverLift` | `4` | The chevron lifts this much while the peek is hovered, as far as the peek's apex rises. |
| `chevronArcGap` | `8` | Chevron bottom → the resting peek's apex (outer edge) (v2, #97; was 10). |
| `reservedTop` | derived | `marginTop` + `dotSize` (28): the strip the dots reserve, and the negative margin full-screen shell windows use to cover it (#83). |
| `reservedBottom` | `48` | The same for the inactive bar. Just fits the chevron with its hover lift (47) (Alex, #148; was `statusBottom` + `statusHeight`, 64). |
| `statusX` | `32` | Screen left → the inactive status row (v2, #97). |
| `statusBottom` | `28` | Screen bottom → bottom of the active pills' row. The inactive status is centred between the window frame and the screen edge instead (#123) (v2, #97; was 34). |
| `statusHeight` | `36` | The active pills' row (see `statusBottom`); items centred in it. |
| `statusGap` | `14` | Between status items (clock, battery, Wi-Fi) (v2, #97; was 24; the bolt is inside the battery since #114). |
| `iconStatus` | `15` | The Wi-Fi glyph in the inactive status (the bolt moved into the battery, #114). |
| `batteryBar` | `22 × 11` | Status battery glyph body, without the nub (`BatteryIcon.qml`, one fill bar; v2, #97). |
| `batteryBarStroke` / `batteryBarInset` / `batteryBarRadius` | `1.5` / `1.5` / `3` | Status battery outline, outline → fill bar, corners. |
| `batteryBarNub` | `1.5 × 4`, gap `1` | Status battery nub (`batteryBarNubWidth`, `batteryBarNubHeight`, `batteryBarNubGap`). |
| `batteryBarBolt` | `10` | Status battery (and the active battery pill): the charging bolt's icon size, centred on the body (#114; agent decision, by eye: 13 cut the outline). |
| `batteryBoltStroke` | `1` | Lucide stroke of the solid charging bolt (`zap`, filled), both glyph sizes (#114; agent decision: the default 2 blurs the zig-zag at 10). Over the fill bar the bolt is `onFill`, over the empty part `textPrimary`. |

---

## Typography

| Token | Value | Notes |
|---|---|---|
| `fontFamily` | `JetBrains Mono Nerd Font` | Single family for everything. |
| `fontClockLarge` | `44` | Active clock and the lock screen's, `fontWeightLight` (v2, #98; was 48; lock screen since #101, which removed `fontClockLock` 64). |
| `fontClockSmall` | `15` | Inactive status clock, `fontWeightMedium` (v2, #97; was 36). |
| `fontTitle` | `32` | Card titles. |
| `fontLabel` | `18` | Labels, list rows, notification app name. |
| `fontSmall` | `15` | `textMuted` lines: notification body, status, sub-labels. |
| `fontTiny` | `14` | Ages, tile labels, key hints. |
| `fontWeight` | `Regular` | The default weight (v2 adds Light, Medium, SemiBold). |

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
| `fontWeightLight` | `300` | The active clock and the lock screen clock (#101). |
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
| `toggleKnobColor` | `#ffffff` | Knob when off; when on it is `textOnAccent` (#125). |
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
| `iconLauncher` | `24` | Icons on the arc (v2, #98; was 40). |
| `iconBar` | `44` | Compact status (Wi-Fi). |
| `iconPill` | `16` | Icons in the active pills and quick-settings segments (v2, #98; was 28). |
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
| `arcIconDelay` | `80` ms | Open: delay before the centre launcher icon comes in (v2 spec §5, #98; was 60). |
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
| `scaleHoverGlyph` | `1.1` | IconButton glyph on hover (`durFast`, `easeEnter`). |
| `scalePress` | `0.96` | Whole Pill on press (`durFast`, `easeExit`, back with `easeEnter`). |
| `scaleCardOpen` | `0.92` | Card open: scale from this to 1 (`durNormal`, `easeEnter`); close reverses with `easeExit`. |
| `opacityDisabled` | `0.4` | Content of a disabled component; the outline is unchanged. |
| `opacityHover` | `0.5` | v1: outline of a hovered, non-selected list row (v2 rows use `fillHover`). |
| `barSlide` | `8` | The pills fade in and rise from this far below (v2, #98; was 16). |
| `notificationSlide` | `16` | A new notification slides in from this far above (`durNormal`, `easeEnter`). |

### Input

| Token | Value | Notes |
|---|---|---|
| `scrollStep` | `0.05` | One scroll step on a 0–1 value: ±5 percentage points, clamped (sliders; quick-settings volume / brightness, design doc §3.3). One wheel notch = 120 units of `angleDelta`; smaller deltas add up. |

### Hyprland equivalents

Hyprland `speed` is in deciseconds (1 = 100 ms). Sizes (`strokeFrame`, `radiusFrame`,
`gapsOut`) are divided by the monitor scale and rounded, so the window frame matches
the mockups 1:1 in physical px (#62); unlike the shell, which follows the scale since
#113 (design doc §1.5). On scale 1.6: border 1, rounding 6, gaps 10; the border never goes below 1.

| Token | Hyprland |
|---|---|
| `easeEnter` | curve `satsuma_enter`, bezier `0.34, 1.56, 0.64, 1` |
| `easeExit` | curve `satsuma_exit`, bezier `0.33, 1, 0.68, 1` (cubic ease-out) |
| `durFast` / `durNormal` / `durMax` | speed `1.5` / `2.5` / `3.5` |
| `gapsOut` | `general.gaps_out` `16` through `px()` (all sides) |
| `scaleCardOpen` | window `popin 92%` (windows open/close like cards; agent decision #9, confirmed by Alex in #144) |

## Theme-sync roles

Every theme-sync target (design doc §3.8) uses these matugen roles (#125):

| App role | Material role |
|---|---|
| accent, cursor, active border / focus ring | `primary` |
| text on accent | `on_primary` |
| background (terminal, tmux, Neovim floats) | `surface` |
| raised background (tmux bar, panels) | `surface_container` |
| foreground | `on_surface` |
| muted text | `on_surface_variant` |
| selection background / text | `primary_container` / `on_primary_container` |
| error | `error` |
| inactive window border | fixed `#909090` |

Checked on every run: `on_surface` on `surface` ≥ 7:1, `primary` on `surface` ≥ 3:1,
`on_primary` on `primary` ≥ 4.5:1.
