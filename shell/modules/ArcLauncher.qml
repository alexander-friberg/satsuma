pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.config
import qs.services
import qs.theme

// The five apps above the arc (bar-active.md → Arc launcher; v2 spec §4–5, #98):
// Lucide `iconLauncher` 24 at `launcherIconStroke` 1.5, centres `arcIconSpacing`
// apart in x around the arc's centre, each `arcIconOffset` above the arc measured
// vertically at its x, so they follow the arc while it grows.
//
// Open: from `arcIconDelay` the icons fade in and rise `arcIconRise` along the arc,
// centre first, then outward in pairs `stagger` apart, `durFast` each, easeEnter:
// 80 + 2 × 30 + 150 = 290 ms ≤ durMax. Close: all together, `durClose`, easeExit.
// Hover: a `arcIconHit` circle in `fillPressed` and a name tag `nameTagGap` above
// it. Click: launch the app and close the overlay. Keys 1–5 do the same (Overlay,
// #117).
Item {
    id: root

    // The arc's circle: centre (in this item's parent) and radius.
    required property real centreX
    required property real centreY
    required property real radius

    readonly property real middle: (Config.launcherApps.length - 1) / 2

    // The arc's top edge (stroke centre) at horizontal offset `dx` from its centre.
    function arcYAt(dx: real): real {
        return root.centreY - Math.sqrt(Math.max(0, root.radius * root.radius - dx * dx));
    }

    Repeater {
        model: Config.launcherApps

        Item {
            id: slot

            required property var modelData
            required property int index

            // 0 = on its way in, hidden; 1 = in place.
            property real rise: 0
            readonly property bool usable: slot.modelData.app !== ""
            readonly property real dx: (slot.index - root.middle) * Theme.arcIconSpacing
            // Centre first, then pairs outward.
            readonly property int ring: Math.round(Math.abs(slot.index - root.middle))
            readonly property bool hovered: mouse.containsMouse

            width: Theme.arcIconHit
            height: Theme.arcIconHit
            x: root.centreX + slot.dx - width / 2
            y: root.arcYAt(slot.dx) - Theme.arcIconOffset + (1 - slot.rise) * Theme.arcIconRise - height / 2
            opacity: slot.rise * (slot.usable ? 1 : Theme.opacityDisabled)

            // Hover circle.
            HighlightPlate {
                anchors.fill: parent
                radius: width / 2
                lit: slot.hovered
            }

            Icon {
                anchors.centerIn: parent
                name: slot.modelData.icon
                size: Theme.iconLauncher
                strokeWidth: Theme.lucideStroke(Theme.launcherIconStroke, Theme.iconLauncher)
                color: Theme.textPrimary
            }

            // Name tag: the app's name above the circle.
            NameTag {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.top
                anchors.bottomMargin: Theme.nameTagGap
                text: slot.usable ? Apps.nameOf(slot.modelData.app) : ""
                shown: slot.hovered
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                enabled: slot.usable && ShellState.active
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (Apps.launch(slot.modelData.app))
                        ShellState.close();
                }
            }

            // One Transition per direction (see Pill).
            states: State {
                name: "up"
                when: ShellState.active
                PropertyChanges { slot.rise: 1 }
            }
            transitions: [
                Transition {
                    to: "up"
                    SequentialAnimation {
                        PauseAnimation { duration: Theme.arcIconDelay + slot.ring * Theme.stagger }
                        NumberAnimation { property: "rise"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
                    }
                },
                Transition {
                    from: "up"
                    NumberAnimation { property: "rise"; duration: Theme.durClose; easing.type: Theme.easeExit }
                }
            ]
        }
    }
}
