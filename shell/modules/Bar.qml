pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.theme

// The always-on shell surfaces, per monitor (design doc §3.1 inactive state, §3.6):
// - `satsuma-bar` along the bottom edge: compact status; the primary monitor also
//   gets the arc peek. Takes no input until the active state needs it.
// - `satsuma-dots` along the top edge: the workspace dots; only the dot row takes
//   input.
// Windows keep the screen: no exclusive zones (spacing comes from Hyprland's
// gaps_out, design doc §6 Q8).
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
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "satsuma-bar"
                WlrLayershell.layer: WlrLayer.Top
                mask: Region {}

                CompactStatus {
                    id: status

                    // Top of the status above the screen bottom.
                    readonly property real reach: Theme.statusBottom + Theme.batterySmallHeight / 2 + status.height / 2

                    x: Theme.marginX
                    y: bar.height - status.reach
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
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.namespace: "satsuma-dots"
                WlrLayershell.layer: WlrLayer.Top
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
