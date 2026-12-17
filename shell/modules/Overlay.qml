pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services
import qs.theme

// The active state's backdrop (design doc §3.1, bar-active.md → Background), primary
// monitor only (§3.6): `satsuma-overlay` covers the screen while the active state is
// up. Hyprland blurs what's behind (layer rule, #9); the overlay dims it and adds the
// bottom scrim. The bar itself is not here: it is the one bar (BarScene, #86), which
// moves above this layer while active.
//
// Closes on Esc (this layer has the keyboard) or a click on empty space the bar
// doesn't cover (the strip under the dots). Keys 1–5 launch the arc's apps left →
// right, like a click on them (#117). Fades in with easeEnter and out with
// easeExit, durNormal (≤ durMax).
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
                // Top; the bar moves to Overlay above it while active, and the dots
                // sit on Overlay in both states.
                WlrLayershell.layer: WlrLayer.Top
                WlrLayershell.keyboardFocus: ShellState.active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                Item {
                    id: scene

                    anchors.fill: parent
                    focus: true
                    // A card closes first (it normally has the keyboard itself).
                    Keys.onEscapePressed: ShellState.card !== "" ? ShellState.closeCard() : ShellState.close()
                    // 1–5 (number row or keypad): the arc app at that place, then close,
                    // as a click does (#117). Not while a card is open; an empty slot
                    // does nothing.
                    Keys.onPressed: event => {
                        const i = event.key - Qt.Key_1;
                        if (ShellState.card !== "" || i < 0 || i >= Config.launcherApps.length)
                            return;
                        event.accepted = true;
                        const app = Config.launcherApps[i].app;
                        if (app !== "" && Apps.launch(app))
                            ShellState.close();
                    }

                    state: ShellState.active ? "active" : ""
                    states: State {
                        name: "active"
                        PropertyChanges { backdrop.opacity: 1 }
                    }
                    transitions: [
                        Transition {
                            to: "active"
                            NumberAnimation {
                                property: "opacity"
                                duration: Theme.durNormal
                                easing.type: Theme.easeEnter
                                easing.overshoot: Theme.overshoot
                            }
                        },
                        Transition {
                            from: "active"
                            NumberAnimation {
                                property: "opacity"
                                duration: Theme.durClose
                                easing.type: Theme.easeExit
                            }
                        }
                    ]

                    Backdrop {
                        id: backdrop

                        anchors.fill: parent
                        opacity: 0
                    }

                    // Empty space closes: the open card first, else the active state.
                    MouseArea {
                        anchors.fill: parent
                        onClicked: ShellState.card !== "" ? ShellState.closeCard() : ShellState.close()
                    }
                }
            }
        }
    }
}
