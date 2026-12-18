pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Every color, size, font and timing in Satsuma.
// Source of truth: docs/design/tokens.md. Change a value there first, then here,
// and keep the names identical. This is the only file allowed to hold literals
// (design doc §4.3.1).
Singleton {
    id: root

    // ── Color ────────────────────────────────────────────────────────────────
    // Qt writes alpha first: #AARRGGBB.

    // Outline (one outline color, design doc §1.2)
    readonly property color outline: "#909090"
    readonly property color outlineInBar: "#d9909090"

    // Surfaces
    readonly property color surface: "#2d2d2d"
    readonly property color scrim: "#0f0f12"
    readonly property int scrimHeight: 280
    readonly property color scrimBar: "#8c000000" // v2 backdrop scrim: black .55 (#98)
    readonly property color wallpaperDim: "#61000000" // black .38 (v2, #98)

    // Content
    readonly property color text: "#ffffff"
    readonly property color textMuted: "#a6a6a6"
    readonly property color switchOff: "#986363"
    readonly property color dotActive: "#ebffffff" // white .92 (v2, #97)
    readonly property color dotInactive: "#66ffffff" // white .40 (v2, #97)
    readonly property color batteryLow: root.switchOff // alias, not a new color

    // v2: glass, fills and text (#94; tokens.md → v2). No outline colour in v2.
    readonly property color glassFill: "#b81e1e22" // rgba(30,30,34,.72)
    readonly property color glassFillBar: "#731e1e22" // rgba(30,30,34,.45)
    readonly property color glassBorder: "#1affffff" // white .10
    readonly property color glassBorderBar: "#24ffffff" // white .14
    readonly property color separator: "#14ffffff" // white .08
    readonly property color fillTile: "#0fffffff" // white .06
    readonly property color fillHover: "#14ffffff" // white .08
    readonly property color fillControl: "#1fffffff" // white .12
    readonly property color fillSelected: "#2effffff" // white .18
    readonly property color fillPressed: "#24ffffff" // white .14
    readonly property color textPrimary: "#ebffffff" // white .92
    readonly property color textSecondary: "#8cffffff" // white .55
    readonly property color textTertiary: "#73ffffff" // white .45
    // The palette's `primary` / `on_primary` (theme-sync, #125), or the designed pair.
    readonly property color accent: Config.accent !== "" ? Config.accent : "#6d9863"
    readonly property color textOnAccent: Config.textOnAccent !== "" ? Config.textOnAccent : "#0f380d"
    readonly property color onFill: "#1c1c20"
    // Shadows: y offset, blur, colour (tokens.md: shadowCard, shadowLauncher, shadowText).
    readonly property int shadowCardY: 12
    readonly property int shadowCardBlur: 32
    readonly property color shadowCardColor: "#66000000" // black .40
    readonly property int shadowLauncherY: 24
    readonly property int shadowLauncherBlur: 60
    readonly property color shadowLauncherColor: "#73000000" // black .45
    readonly property int shadowTextY: 1
    readonly property int shadowTextBlur: 2
    readonly property color shadowTextColor: "#59000000" // black .35

    // ── Stroke and radius ────────────────────────────────────────────────────
    readonly property int stroke: 3
    readonly property int strokeFrame: 1
    readonly property int strokeDivider: 1
    readonly property int radiusCard: 16
    readonly property int radiusFrame: 10
    // Hyprland decoration.rounding_power (hypr/satsuma.lua), mirrored one-to-one (#85).
    readonly property real radiusFramePower: 4

    // Bar elements and the launcher search field: always fully round.
    function radiusPill(height: real): real {
        return height / 2;
    }

    // Toggles (and switches) are always fully round.
    function radiusSwitch(size: real): real {
        return size / 2;
    }

    // ── Spacing and layout ───────────────────────────────────────────────────
    readonly property int grid: 8
    readonly property int gridCard: 4 // v2: grid inside cards (#94)
    readonly property int marginX: 32
    readonly property int marginTop: 20
    readonly property int gapBar: 56
    // Hyprland gaps_out (hypr/satsuma.lua); mirrored here so Theme stays one-to-one.
    readonly property int gapsOut: 16

    // ── Component sizes ──────────────────────────────────────────────────────
    // v2 bar pills (#98)
    readonly property int pillHeight: 36
    readonly property int pillBatteryWidth: 80
    readonly property int pillMailWidth: 56
    readonly property int pillQuickWidth: 152
    readonly property int pillPowerWidth: 44
    readonly property int radiusBarPill: 10
    readonly property real pillIconStroke: 1.75
    readonly property int pillContentGap: 6
    readonly property int quickSegmentWidth: 36
    readonly property int quickSegmentHeight: 28
    readonly property int quickPadding: 4
    readonly property int radiusQuickSegment: 7
    readonly property int searchHeight: 44
    readonly property int sliderValueWidth: 34
    readonly property int sliderGap: 8
    readonly property int rowHeight: 32
    readonly property int rowPadding: 8
    readonly property int rowGap: 10
    readonly property int rowSpacing: 2
    readonly property int rowCardInset: 8
    readonly property int searchPadding: 16
    readonly property int searchGap: 10
    readonly property int caretWidth: 2
    readonly property int caretHeight: 20
    readonly property int notificationLineGap: 4
    readonly property int notificationBodyLines: 2
    readonly property int notificationVisible: 5
    readonly property int iconEmpty: 24
    readonly property int emptyStatePadding: 28
    readonly property int emptyStateGap: 10
    readonly property int launcherWidth: 640
    readonly property real launcherTop: 0.22
    readonly property real lockClockY: 0.35
    readonly property int lockGap: 48
    readonly property int launcherHintGap: 16
    // v2 launcher (#99)
    readonly property int radiusLauncher: 20
    readonly property int launcherPadding: 12
    readonly property int launcherLabelTop: 14
    readonly property int launcherLabelLeft: 8
    readonly property int launcherLabelBottom: 6
    readonly property int launcherFooterGap: 10
    readonly property int resultRowHeight: 40
    readonly property int radiusResultRow: 10
    readonly property int resultRowGap: 12
    readonly property int cardOffset: 12
    readonly property int cardRowsVisible: 6
    readonly property int cardItemGap: 8
    readonly property int cardLineGap: 6
    readonly property int batteryCardWidth: 32
    readonly property int batteryCardHeight: 16
    readonly property int batteryCardGap: 12
    // v2 card glyph (#96): one proportional fill bar (BatteryIcon.qml)
    readonly property int batteryCardStroke: 1
    readonly property int batteryCardInset: 2
    readonly property int batteryCardRadius: 4
    readonly property int batteryCardNubWidth: 2
    readonly property int batteryCardNubHeight: 6
    readonly property int batteryCardNubGap: 2
    readonly property int batteryCardBolt: 13
    // v2 card bodies (#96)
    readonly property int cardControlRowHeight: 28
    readonly property int rowGroupGap: 6
    readonly property int cardSectionGap: 12
    readonly property int cardLabelGap: 4
    readonly property int cardWidth: 320
    readonly property int cardPadding: 16
    readonly property int cardDividerGap: 10
    // v2 card components (#95; tokens.md → v2 card components)
    readonly property int cardTitleHeight: 24
    readonly property int radiusRow: 8
    readonly property int radiusTile: 12
    readonly property int radiusButton: 6
    readonly property int radiusChip: 7
    readonly property int radiusSegmentTrack: 8
    readonly property int radiusSegment: 6
    readonly property int toggleWidth: 30
    readonly property int toggleHeight: 18
    readonly property int toggleKnob: 14
    readonly property int toggleInset: 2
    readonly property color toggleKnobColor: "#ffffff"
    readonly property int toggleShadowY: 1
    readonly property int toggleShadowBlur: 3
    readonly property color toggleShadowColor: "#59000000" // black .35
    readonly property int buttonHeight: 24
    readonly property int buttonPadding: 10
    readonly property color fillButton: "#1affffff" // white .10
    readonly property color fillButtonHover: "#29ffffff" // white .16
    readonly property color fillButtonPressed: "#38ffffff" // white .22
    readonly property int sliderHeight: 26
    readonly property color sliderFill: "#e0ffffff" // white .88
    readonly property int sliderIconInset: 8
    readonly property int iconSlider: 14
    readonly property int meterHeight: 4
    readonly property color meterFill: "#d9ffffff" // white .85
    readonly property int segmentedHeight: 28
    readonly property int segmentedPadding: 2
    readonly property int segmentShadowY: 1
    readonly property int segmentShadowBlur: 2
    readonly property color segmentShadowColor: "#4d000000" // black .30
    readonly property real opacityUnselected: 0.75
    readonly property int chipSize: 24
    readonly property int iconChip: 14
    readonly property int appChipSize: 28
    readonly property int iconAppChip: 16
    readonly property int tilePaddingV: 10
    readonly property int tilePaddingH: 12
    readonly property int notificationTileGap: 6
    readonly property int iconSearch: 18
    readonly property color iconMuted: "#99ffffff" // white .60
    readonly property int iconClose: 14
    readonly property int cardControlGap: 8
    readonly property int dotSize: 8
    readonly property int dotPitch: 16 // dot 8 + gap 8
    readonly property int dotActiveWidth: 24
    readonly property int arcWidth: 560
    readonly property int arcHeight: 70
    readonly property int arcBottom: 80
    readonly property color arcColor: "#73ffffff" // white .45 (v2, #98)
    readonly property int gapPills: 8
    // v2 arc icons (#98): equal x steps, each `arcIconOffset` above the arc at its x
    readonly property int arcIconOffset: 38
    readonly property int arcIconSpacing: 120
    readonly property int arcIconRise: 12
    readonly property int arcIconHit: 48
    readonly property real launcherIconStroke: 1.5
    readonly property int nameTagHeight: 22
    readonly property int nameTagPadding: 8
    readonly property int nameTagGap: 8
    readonly property int radiusNameTag: 4
    // Clock and date in the active bar, by their baselines above the screen bottom
    // (measured on v2/bar-active.png: y 992.5 and 1016)
    readonly property int clockBaselineBottom: 88
    readonly property int dateBaselineBottom: 64
    // v2 arc peek (#97): a small arc floating above the screen edge
    readonly property real arcStroke: 2
    readonly property int arcPeekChord: 160
    readonly property int arcPeekRise: 12
    readonly property int arcPeekBaseline: 16
    readonly property color arcPeekColor: "#8cffffff" // white .55
    readonly property int arcPeekHoverChord: 200
    readonly property int arcPeekHoverRise: 16
    readonly property color arcPeekHoverColor: "#ccffffff" // white .80
    readonly property int arcPeekHitWidth: 240
    readonly property int arcPeekHitHeight: 48
    // v2 status battery glyph (#97; BatteryIcon.qml)
    readonly property int batteryBarWidth: 22
    readonly property int batteryBarHeight: 11
    readonly property real batteryBarStroke: 1.5
    readonly property real batteryBarInset: 1.5
    readonly property int batteryBarRadius: 3
    readonly property real batteryBarNubWidth: 1.5
    readonly property int batteryBarNubHeight: 4
    readonly property int batteryBarNubGap: 1
    readonly property int batteryBarBolt: 10
    // Lucide units: thin, so the solid bolt keeps its zig-zag at this size (#114).
    readonly property real batteryBoltStroke: 1
    // The strips the bar surfaces reserve (Bar.qml), and the negative margins
    // full-screen shell windows use to cover them (#83). The bottom one just fits the
    // chevron with its hover lift (#148).
    readonly property int reservedTop: marginTop + dotSize
    readonly property int reservedBottom: 48
    readonly property int chevronWidth: 14
    readonly property int chevronHeight: 6
    readonly property real chevronStroke: 1.75
    readonly property color chevronColor: "#b3ffffff" // white .70
    readonly property int chevronHoverLift: 4
    readonly property int chevronArcGap: 8
    readonly property int statusX: 32
    readonly property int statusBottom: 28
    readonly property int statusHeight: 36
    readonly property int statusGap: 14
    readonly property int iconStatus: 15

    // ── Typography ───────────────────────────────────────────────────────────
    readonly property string fontFamily: "JetBrains Mono Nerd Font"
    readonly property int fontClockLarge: 44
    readonly property int fontClockSmall: 15
    readonly property int fontTitle: 32
    readonly property int fontLabel: 18
    readonly property int fontSmall: 15
    readonly property int fontTiny: 14
    readonly property int fontWeight: Font.Normal // Regular
    // v2 type (#94)
    readonly property int fontCaption: 11
    readonly property int fontBody: 12
    readonly property int fontRow: 13
    readonly property int fontEmphasis: 14
    readonly property int fontInput: 18
    readonly property int fontWeightLight: Font.Light // 300
    readonly property int fontWeightMedium: Font.Medium // 500
    readonly property int fontWeightSemiBold: Font.DemiBold // 600

    // ── Icons ────────────────────────────────────────────────────────────────
    // iconSet: Lucide SVGs bundled in shell/assets/icons/.
    readonly property string iconDir: Quickshell.shellPath("assets/icons")
    readonly property int iconStroke: 2
    readonly property int iconLauncher: 24
    readonly property int iconBar: 44
    readonly property int iconPill: 16
    readonly property int iconRow: 14

    // Path of a bundled Lucide icon, e.g. icon("wifi").
    function icon(name: string): string {
        return root.iconDir + "/" + name + ".svg";
    }

    // Lucide stroke width (24-unit viewBox) that renders `px` wide at `size`.
    // Used for component glyphs, which render at `stroke` (tokens.md, iconStroke).
    function lucideStroke(px: real, size: real): real {
        return px * 24 / size;
    }

    // ── Motion ───────────────────────────────────────────────────────────────
    // Every duration is 0 when Config.reducedMotion is true (design doc §1.3).
    // Components read durations only from here.
    readonly property int durFast: Config.reducedMotion ? 0 : 150
    readonly property int durNormal: Config.reducedMotion ? 0 : 250
    readonly property int durMax: Config.reducedMotion ? 0 : 350
    readonly property int stagger: Config.reducedMotion ? 0 : 30
    readonly property int arcIconDelay: Config.reducedMotion ? 0 : 80
    // v2: closing the active state (#94).
    readonly property int durClose: Config.reducedMotion ? 0 : 200
    // Caret on/off step, not an animation; 0 = steady caret.
    readonly property int caretBlink: Config.reducedMotion ? 0 : 500

    // Appearing, growing, moving into place.
    readonly property int easeEnter: Easing.OutBack
    readonly property real overshoot: 1.2
    // Disappearing, shrinking, fading.
    readonly property int easeExit: Easing.OutCubic

    // ── States ───────────────────────────────────────────────────────────────
    readonly property real scalePress: 0.96
    readonly property real scaleHoverGlyph: 1.1
    readonly property real scaleCardOpen: 0.92
    readonly property real opacityDisabled: 0.4
    readonly property real opacityHover: 0.5
    readonly property int barSlide: 8
    readonly property int notificationSlide: 16

    // ── Input ────────────────────────────────────────────────────────────────
    readonly property real scrollStep: 0.05
}
