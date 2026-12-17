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
    readonly property int scrimHeight: 240
    readonly property color wallpaperDim: "#66000000" // design doc §6 Q5: tune by eye

    // Content
    readonly property color text: "#ffffff"
    readonly property color textMuted: "#a6a6a6"
    readonly property color switchOff: "#986363"
    readonly property color switchNeutral: "#d9d9d9"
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
    readonly property color accent: "#6d9863"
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
    readonly property int strokeFrame: 6
    readonly property int strokeDivider: 1
    readonly property int radiusCard: 16
    readonly property int radiusFrame: 56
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
    readonly property int marginX: 56
    readonly property int marginBottom: 40
    readonly property int marginTop: 20
    readonly property int gapBar: 56
    // Hyprland gaps_out (hypr/satsuma.lua); mirrored here so Theme stays one-to-one.
    readonly property int gapsOut: 16

    // ── Component sizes ──────────────────────────────────────────────────────
    readonly property int pillHeight: 56
    readonly property int pillWideWidth: 192
    readonly property int pillNarrowWidth: 104
    readonly property int searchHeight: 44
    readonly property int pillCompactHeight: 38
    readonly property int pillCompactWidth: 132
    readonly property int sliderValueWidth: 34
    readonly property int sliderGap: 8
    readonly property int rowHeight: 32
    readonly property int rowPadding: 8
    readonly property int rowGap: 10
    readonly property int rowSpacing: 2
    readonly property int rowCardInset: 8
    readonly property int badgeSize: 24
    readonly property int badgePadding: 8
    readonly property int badgeRing: 3
    readonly property int badgeOffsetTop: 8
    readonly property int badgeOffsetRight: 4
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
    readonly property real launcherTop: 0.24
    readonly property real lockClockY: 0.35
    readonly property int lockGap: 48
    readonly property int launcherHintGap: 32
    readonly property int pressedRing: 40
    readonly property int pressedRingStroke: 3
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
    readonly property int arcWidth: 600
    readonly property int arcHeight: 80
    readonly property int arcBottom: 120
    readonly property int gapBatteryMail: 72
    readonly property int gapPills: 40
    readonly property int arcIconOffset: 56
    readonly property int arcIconStep: 12 // degrees
    readonly property int arcIconLift: 8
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
    readonly property int arcPeekHitHeight: 56
    // batterySmall 68 × 28: the battery's place in the v1 active bar (#84); the v2
    // status glyph scales up to it there until #98
    readonly property int batterySmallWidth: 68
    readonly property int batterySmallHeight: 28
    // v2 status battery glyph (#97; BatteryIcon.qml)
    readonly property int batteryBarWidth: 22
    readonly property int batteryBarHeight: 11
    readonly property real batteryBarStroke: 1.5
    readonly property real batteryBarInset: 1.5
    readonly property int batteryBarRadius: 3
    readonly property real batteryBarNubWidth: 1.5
    readonly property int batteryBarNubHeight: 4
    readonly property int batteryBarNubGap: 1
    // Derived (#83): the strips the bar surfaces reserve (Bar.qml), and the negative
    // margins full-screen shell windows use to cover them.
    readonly property int reservedTop: marginTop + dotSize
    readonly property int reservedBottom: statusBottom + statusHeight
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
    readonly property int fontClockLarge: 48
    readonly property int fontClockLock: 64
    readonly property int fontClockSmall: 15
    readonly property int fontTitle: 32
    readonly property int fontLabel: 18
    readonly property int fontSmall: 15
    readonly property int fontTiny: 14
    readonly property int fontBadge: 14
    readonly property int fontBadgeWeight: Font.Bold // the only bold text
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
    readonly property int iconLauncher: 40
    readonly property int iconBar: 44
    readonly property int iconPill: 28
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
    readonly property int arcIconDelay: Config.reducedMotion ? 0 : 60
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
    readonly property real scaleHover: 1.06
    readonly property real scalePress: 0.96
    readonly property real scaleHoverGlyph: 1.1
    readonly property real scaleCardOpen: 0.92
    readonly property real scaleBadgePop: 1.15
    readonly property real opacityDisabled: 0.4
    readonly property real opacityHover: 0.5
    readonly property int barSlide: 16
    readonly property int notificationSlide: 16

    // ── Input ────────────────────────────────────────────────────────────────
    readonly property real scrollStep: 0.05
}
