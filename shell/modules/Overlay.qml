pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

// The active state (design doc §3.1, bar-active.md), primary monitor only (§3.6):
// `satsuma-overlay` covers the screen while it is open. Hyprland blurs what's behind
// (layer rule, #9); the overlay dims it, adds the bottom scrim and shows the full
// bar. The arc and the clock start exactly where the inactive bar draws them and
// move into place, so the inactive bar hides its own copies while the overlay is up.
//
// Closes on Esc, a click on empty space, or IPC (`satsuma toggleOverlay`).
// Opening uses easeEnter, closing easeExit; every step takes durNormal (≤ durMax).
//
// Quickshell's type info marks PanelWindow uncreatable (it's created through a
// proxy), so qmllint warns although it works: silenced on that line only (#18).
Scope {
    Variants {
        model: Quickshell.screens

        Scope {
            id: monitor

            required property ShellScreen modelData

            PanelWindow { // qmllint disable uncreatable-type
                id: overlay

                screen: monitor.modelData
                visible: Workspaces.isPrimary(monitor.modelData) && ShellState.overlayUp
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                color: "transparent"
                // Full screen, over the strips the bar and the dots reserve, so the dim
                // and the blur cover everything (#83; tokens.md → reservedTop).
                exclusionMode: ExclusionMode.Ignore
                // The lint types lack PanelWindow's `margins` group (works at runtime).
                margins.top: -Theme.reservedTop // qmllint disable missing-property
                margins.bottom: -Theme.reservedBottom // qmllint disable missing-property
                WlrLayershell.namespace: "satsuma-overlay"
                // Top, like the bar; the dots sit on Overlay, above it (both states).
                WlrLayershell.layer: WlrLayer.Top
                WlrLayershell.keyboardFocus: ShellState.active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                Item {
                    id: scene

                    // Bottom row centre line (bar-active.md: everything `marginBottom`
                    // above the screen bottom, centred on one line).
                    readonly property real lineY: scene.height - Theme.marginBottom - Theme.pillHeight / 2
                    // The compact clock's centre (CompactStatus is centred on the
                    // small battery, `statusBottom` above the screen bottom).
                    readonly property real compactY: scene.height - Theme.statusBottom - Theme.batterySmallHeight / 2
                    readonly property real compactScale: Theme.fontClockSmall / Theme.fontClockLarge

                    anchors.fill: parent
                    focus: true
                    // A card closes first (it normally has the keyboard itself).
                    Keys.onEscapePressed: ShellState.card !== "" ? ShellState.closeCard() : ShellState.close()

                    state: ShellState.active ? "active" : ""
                    states: State {
                        name: "active"
                        PropertyChanges {
                            backdrop.opacity: 1
                            arc.y: scene.height - Theme.arcBottom - Theme.arcHeight - Theme.stroke / 2
                            clockText.scale: 1
                            clockText.x: (scene.width - clockText.width) / 2
                            clockText.y: scene.lineY - clockText.height / 2
                            bar.opacity: 1
                            bar.y: scene.lineY - bar.height / 2
                        }
                    }
                    // One Transition per direction: a Behavior with a conditional
                    // easing picks the previous direction's curve (see Pill).
                    transitions: [
                        Transition {
                            to: "active"
                            NumberAnimation {
                                properties: "opacity,x,y,scale"
                                duration: Theme.durNormal
                                easing.type: Theme.easeEnter
                                easing.overshoot: Theme.overshoot
                            }
                        },
                        Transition {
                            from: "active"
                            NumberAnimation {
                                properties: "opacity,x,y,scale"
                                duration: Theme.durNormal
                                easing.type: Theme.easeExit
                            }
                        }
                    ]

                    Backdrop {
                        id: backdrop

                        anchors.fill: parent
                        opacity: 0
                    }

                    // Empty space closes; the bar's own controls take their clicks.
                    MouseArea {
                        anchors.fill: parent
                        // Empty space: closes the open card, else the overlay.
                        onClicked: ShellState.card !== "" ? ShellState.closeCard() : ShellState.close()
                    }

                    Arc {
                        id: arc

                        x: (scene.width - arc.width) / 2
                        // Inactive: the arc peek's place (ArcPeek: apex's outer edge
                        // that far above the screen bottom).
                        y: scene.height - arc.riseAt(Theme.arcPeekWidth) - Theme.stroke / 2
                    }

                    ArcLauncher {
                        anchors.fill: parent
                        centreX: arc.x + arc.width / 2
                        // The apex's stroke centre is half a stroke below the arc's top.
                        centreY: arc.y + Theme.stroke / 2 + arc.radius
                        radius: arc.radius
                    }

                    SystemClock {
                        id: clock

                        precision: SystemClock.Minutes
                    }

                    // Drawn at the large size and scaled down to the compact clock's
                    // size and place when inactive.
                    Text {
                        id: clockText

                        text: Qt.formatTime(clock.date, "HH:mm")
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontClockLarge
                        font.weight: Theme.fontWeight
                        scale: scene.compactScale
                        // Scaling is about the centre, so place the centre.
                        x: Theme.marginX + clockText.width * scene.compactScale / 2 - clockText.width / 2
                        y: scene.compactY - clockText.height / 2
                    }

                    // A card asked for by key (#32): placed on its pill at the bar's
                    // resting line, not where the sliding bar is right now. Waits for
                    // the first layout when the overlay was hidden (size 0 until then).
                    function placeRequested(): void {
                        const kind = ShellState.requestedCard;
                        if (kind === "" || scene.width <= 0 || scene.height <= 0 || !Workspaces.isPrimary(monitor.modelData))
                            return;
                        ShellState.requestedCard = "";
                        const a = bar.anchorOf(kind);
                        const p = scene.mapToItem(null, a.x, scene.lineY - bar.height / 2 + a.y);
                        ShellState.openCard(kind, p.x, p.y);
                    }

                    onWidthChanged: scene.placeRequested()
                    onHeightChanged: scene.placeRequested()

                    Connections {
                        target: ShellState

                        function onRequestedCardChanged(): void {
                            scene.placeRequested();
                        }
                    }

                    ActiveBar {
                        id: bar

                        width: scene.width
                        opacity: 0
                        y: scene.lineY - bar.height / 2 + Theme.barSlide
                    }
                }
            }
        }
    }
}
