pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.config
import qs.services
import qs.theme

// The five apps above the arc (bar-active.md → Arc launcher). Slots sit at equal
// angle steps (`arcIconStep`) on a circle `arcIconOffset` outside the arc's stroke,
// around the arc's own centre, so they follow the arc while it rises.
//
// Open: after `arcIconDelay`, the icons rise out of the arc one by one (`stagger`),
// each `durFast`, easeEnter: 60 + 4 × 30 + 150 = 330 ms ≤ durMax. Close: all together,
// durFast, easeExit. Hover: lift `arcIconLift` along the normal and grow to
// `scaleHoverGlyph`. Click: launch the app and close the overlay.
Item {
    id: root

    // The arc's circle: centre (in this item's parent) and radius.
    required property real centreX
    required property real centreY
    required property real radius

    Repeater {
        model: Config.launcherApps

        Item {
            id: slot

            required property var modelData
            required property int index

            // 0 = on the arc, hidden; 1 = in place.
            property real rise: 0
            property real lift: 0
            readonly property bool usable: slot.modelData.app !== ""
            readonly property real angle: (slot.index - (Config.launcherApps.length - 1) / 2)
                                          * Theme.arcIconStep * Math.PI / 180
            readonly property real distance: root.radius + slot.rise * Theme.arcIconOffset + slot.lift

            width: Theme.iconLauncher
            height: Theme.iconLauncher
            x: root.centreX + Math.sin(slot.angle) * slot.distance - width / 2
            y: root.centreY - Math.cos(slot.angle) * slot.distance - height / 2
            opacity: slot.rise * (slot.usable ? 1 : Theme.opacityDisabled)

            Icon {
                id: glyph

                anchors.fill: parent
                name: slot.modelData.icon
                size: Theme.iconLauncher
                color: Theme.text
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                enabled: slot.usable
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (Apps.launch(slot.modelData.app))
                        ShellState.close();
                }
            }

            // One Transition per direction: a Behavior with a conditional easing
            // picks the previous direction's curve (see Pill).
            states: [
                State {
                    name: "up"
                    when: ShellState.active && !mouse.containsMouse
                    PropertyChanges { slot.rise: 1 }
                },
                State {
                    name: "hovered"
                    when: ShellState.active && mouse.containsMouse
                    PropertyChanges {
                        slot.rise: 1
                        slot.lift: Theme.arcIconLift
                        glyph.scale: Theme.scaleHoverGlyph
                    }
                }
            ]
            transitions: [
                Transition {
                    from: ""
                    to: "up"
                    SequentialAnimation {
                        PauseAnimation { duration: Theme.arcIconDelay + slot.index * Theme.stagger }
                        NumberAnimation { property: "rise"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
                    }
                },
                Transition {
                    from: "up"
                    to: "hovered"
                    NumberAnimation { properties: "lift,scale"; duration: Theme.durFast; easing.type: Theme.easeEnter; easing.overshoot: Theme.overshoot }
                },
                Transition {
                    from: "hovered"
                    to: "up"
                    NumberAnimation { properties: "lift,scale"; duration: Theme.durFast; easing.type: Theme.easeExit }
                },
                Transition {
                    to: ""
                    NumberAnimation { properties: "rise,lift,scale"; duration: Theme.durFast; easing.type: Theme.easeExit }
                }
            ]
        }
    }
}
