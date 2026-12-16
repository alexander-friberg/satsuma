pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.theme

// The always-on shell surface, one per monitor (design doc §3.1 inactive state,
// §3.6): layer `satsuma-bar` along the bottom edge with the compact status; the
// primary monitor also gets the arc peek. Windows keep the screen: no exclusive
// zone (spacing comes from Hyprland's gaps_out, design doc §6 Q8), and the surface
// takes no input until the active state needs it.
Scope {
    Variants {
        model: Quickshell.screens

        // Quickshell's type info marks PanelWindow uncreatable (it's created through a
        // proxy), so qmllint warns although it works: silenced for this line only.
        PanelWindow { // qmllint disable uncreatable-type
            id: bar

            required property ShellScreen modelData
            readonly property bool primary: Workspaces.isPrimary(bar.modelData)

            screen: bar.modelData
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
    }
}
