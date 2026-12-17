pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.theme

// The always-on shell surfaces, per monitor (design doc §3.1 inactive state, §3.6):
// - `satsuma-bar` along the bottom edge: compact status; the primary monitor also
//   gets the arc peek, which opens the active state on click (#20); with
//   `revealOnEdgeHover`, so does hovering a `grid`-high strip at the bottom edge.
// - `satsuma-dots` along the top edge: the workspace dots; only the dot row takes
//   input.
// Both reserve their space (exclusive zone, design doc §3.2, #59), so windows keep
// `gapsOut` from the dots and the compact status: the dots their own height, the
// bottom the compact status (`statusBottom` + battery), not the taller arc peek.
//
// Quickshell's type info marks PanelWindow uncreatable (it's created through a
// proxy), so qmllint warns although it works: silenced on those lines only.
Scope {
    Variants {
        model: Quickshell.screens

        Scope {
            id: monitor

            required property ShellScreen modelData

            PanelWindow { // qmllint disable uncreatable-type
                id: bar

                readonly property bool primary: Workspaces.isPrimary(monitor.modelData)

                screen: monitor.modelData
                anchors {
                    bottom: true
                    left: true
                    right: true
                }
                implicitHeight: Math.ceil(Math.max(status.reach, peek.visible ? peek.reach : 0))
                color: "transparent"
                exclusionMode: ExclusionMode.Normal
                exclusiveZone: Theme.statusBottom + Theme.batterySmallHeight
                WlrLayershell.namespace: "satsuma-bar"
                WlrLayershell.layer: WlrLayer.Top
                // Input only where it acts: the arc peek and chevron (primary), and
                // the bottom edge strip when edge reveal is on.
                mask: Region {
                    item: bar.primary ? peek : null

                    Region {
                        item: Config.revealOnEdgeHover && bar.primary ? edge : null
                    }
                }

                CompactStatus {
                    id: status

                    // Top of the status above the screen bottom.
                    readonly property real reach: Theme.statusBottom + Theme.batterySmallHeight / 2 + status.height / 2

                    x: Theme.marginX
                    y: bar.height - status.reach
                }

                Item {
                    id: edge

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: Theme.grid
                    enabled: Config.revealOnEdgeHover && bar.primary

                    HoverHandler {
                        onHoveredChanged: if (hovered) ShellState.open()
                    }
                }

                ArcPeek {
                    id: peek

                    visible: bar.primary
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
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
                implicitHeight: Theme.marginTop + Theme.dotSize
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
                    y: Theme.marginTop
                    width: dotsBar.width
                }
            }
        }
    }
}
