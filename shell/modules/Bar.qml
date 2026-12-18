pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.theme

// The always-on shell surfaces, per monitor (design doc §3.1, §3.6):
// - `satsuma-bar` along the bottom edge: the one bar (BarScene, #86), in both
//   states. On the primary monitor it is screen-high below the dots, so the active
//   state has room, and transparent: inactive it takes input only on the arc peek
//   and chevron (and, with `revealOnEdgeHover`, a `grid`-high strip at the bottom
//   edge); while the active state is up it takes every click, and moves to the
//   Overlay layer, above the overlay's dim and blur (Overlay.qml, on Top).
// - `satsuma-dots` along the top edge: the workspace dots; only the dot row takes
//   input.
// Both reserve their space (exclusive zone, design doc §3.2, #59), so windows keep
// `gapsOut` from these strips: `reservedTop` at the top, `reservedBottom` at the
// bottom (not the taller bar). The dots and the compact status are centred between
// the screen edge and the window frame (#146, #123).
//
// Quickshell's type info marks PanelWindow uncreatable (it's created through a
// proxy), so qmllint warns although it works: silenced on those lines only.
Scope {
    Variants {
        model: Quickshell.screens

        Scope {
            id: monitor

            required property ShellScreen modelData
            // Reserved strip → window frame. `gapsOut` is physical px, like px() in
            // hypr/satsuma.lua (#62).
            readonly property int frameGap: Math.round(Theme.gapsOut / Workspaces.scaleOf(monitor.modelData))

            PanelWindow { // qmllint disable uncreatable-type
                id: bar

                readonly property bool primary: Workspaces.isPrimary(monitor.modelData)
                readonly property bool up: bar.primary && ShellState.overlayUp

                screen: monitor.modelData
                anchors {
                    bottom: true
                    left: true
                    right: true
                }
                implicitHeight: bar.primary ? monitor.modelData.height - Theme.reservedTop : Math.ceil(scene.inactiveReach)
                color: "transparent"
                exclusionMode: ExclusionMode.Normal
                exclusiveZone: Theme.reservedBottom
                WlrLayershell.namespace: "satsuma-bar"
                WlrLayershell.layer: bar.up ? WlrLayer.Overlay : WlrLayer.Top
                // Input only where it acts (see above).
                mask: Region {
                    item: bar.up ? scene : (bar.primary ? scene.peek : null)

                    Region {
                        item: Config.revealOnEdgeHover && bar.primary && !bar.up ? scene.edge : null
                    }
                }

                // The screen, in this surface's coordinates (it is bottom-anchored):
                // cards are placed in screen coordinates.
                Item {
                    id: screenArea

                    y: bar.height - monitor.modelData.height
                    width: bar.width
                    height: monitor.modelData.height
                }

                BarScene {
                    id: scene

                    anchors.fill: parent
                    primary: bar.primary
                    screenSpace: screenArea
                    frameGap: monitor.frameGap
                }
            }

            PanelWindow { // qmllint disable uncreatable-type
                id: dotsBar

                screen: monitor.modelData
                anchors {
                    top: true
                    left: true
                    right: true
                }
                implicitHeight: Theme.reservedTop
                color: "transparent"
                exclusionMode: ExclusionMode.Auto
                WlrLayershell.namespace: "satsuma-dots"
                // Above the overlay (which is on Top): the dots show in both states.
                WlrLayershell.layer: WlrLayer.Overlay
                mask: Region {
                    item: dots.hitArea
                }

                WorkspaceDots {
                    id: dots

                    monitorName: monitor.modelData.name
                    // Centred between the screen edge and the window frame (#146).
                    y: (Theme.reservedTop + monitor.frameGap - Theme.dotSize) / 2
                    width: dotsBar.width
                }
            }
        }
    }
}
