pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Active state, bottom row (bar-active.md → Layout): left the large battery and the
// mail pill, right the quick-settings pill and the power pill, all centred on one
// line `marginBottom` above the screen bottom. The clock and arc in the middle belong
// to the overlay (they move between states). Clicks are wired by later issues
// (#22 quick settings, #24 mail, #29 power, #30 battery).
Item {
    id: root

    implicitHeight: Theme.pillHeight

    Row {
        anchors.left: parent.left
        anchors.leftMargin: Theme.marginX
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.gapBatteryMail

        // Keeps the mail pill in place when there is no battery.
        Item {
            width: Theme.batteryLargeWidth
            height: Theme.batteryLargeHeight
            anchors.verticalCenter: parent.verticalCenter

            BatteryGlyph {
                anchors.fill: parent
                visible: Battery.present
                segments: Theme.batteryLargeSegments
                level: Battery.level
                low: Battery.low
            }
        }

        Pill {
            size: "narrow"
            onScrim: true
            icon: "mail"
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.marginX
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.gapPills

        // Quick settings: four icons, each centred in a quarter of the pill (the
        // pill centres its content; static until #22).
        Pill {
            id: quick

            size: "wide"
            onScrim: true

            Row {
                spacing: quick.width / 4 - Theme.iconBar

                Repeater {
                    model: ["bluetooth", "wifi", "volume-2", "sun"]

                    Icon {
                        required property string modelData

                        name: modelData
                        size: Theme.iconBar
                    }
                }
            }
        }

        Pill {
            size: "narrow"
            onScrim: true
            icon: "power"
        }
    }
}
