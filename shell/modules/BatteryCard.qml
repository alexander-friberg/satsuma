pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the battery card (cards.md → Battery card):
// 1. Charge: the battery glyph (bar style, 4 segments, `batteryLow` under 15%, a bolt
//    while charging), the percentage (`fontTitle`) and time left / to full.
// 2. Health: "Health" and its percentage, a read-only meter, then capacity and charge
//    cycles; health lines hide when the hardware doesn't report them.
// 3. Power profile: Saver / Balanced / Performance tiles (power-profiles-daemon).
// The card only opens with a battery (ActiveBar).
Column {
    id: root

    // "3 h 40 min left", "1 h 5 min to full", "Fully charged", or "" when unknown
    // (pure, for tests).
    function timeText(charging: bool, full: bool, toEmpty: real, toFull: real): string {
        if (full)
            return "Fully charged";
        const s = charging ? toFull : toEmpty;
        if (s <= 0)
            return "";
        const h = Math.floor(s / 3600);
        const m = Math.round((s % 3600) / 60);
        return (h > 0 ? h + " h " : "") + m + " min " + (charging ? "to full" : "left");
    }

    readonly property var tileLabels: ({ "power-saver": "Saver", balanced: "Balanced", performance: "Performance" })
    readonly property var tileIcons: ({ "power-saver": "leaf", balanced: "scale", performance: "zap" })

    width: Theme.cardWidth - 2 * Theme.cardPadding

    // 1. Charge
    Row {
        spacing: Theme.batteryCardGap

        Item {
            width: Theme.batteryCardWidth
            height: Theme.batteryCardHeight

            BatteryGlyph {
                anchors.fill: parent
                segments: Theme.batteryLargeSegments
                level: Battery.level
                low: Battery.low
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            Row {
                spacing: Theme.cardLineGap

                Text {
                    text: Math.round(Battery.level * 100) + "%"
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontTitle
                    font.weight: Theme.fontWeight
                }

                // Charging: the bolt, as in the compact status (battery-charging).
                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Battery.charging
                    name: "zap"
                    size: Theme.iconRow
                }
            }

            Text {
                visible: text !== ""
                text: root.timeText(Battery.charging, Battery.full, Battery.timeToEmpty, Battery.timeToFull)
                color: Theme.textMuted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSmall
                font.weight: Theme.fontWeight
            }
        }
    }

    // 2. Health
    Column {
        visible: Battery.health >= 0
        width: parent.width
        topPadding: Theme.cardSectionGap
        spacing: Theme.cardLabelGap

        Item {
            width: parent.width
            height: healthLabel.height

            Text {
                id: healthLabel

                text: "Health"
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontLabel
                font.weight: Theme.fontWeight
            }

            Text {
                anchors.right: parent.right
                text: Math.round(Battery.health * 100) + "%"
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontLabel
                font.weight: Theme.fontWeight
            }
        }

        Slider {
            width: parent.width
            compact: true
            readOnly: true
            value: Battery.health
        }

        Column {
            width: parent.width
            spacing: Theme.cardLineGap

            Repeater {
                // [label, value]; cycles only when the hardware counts them.
                model: [["Capacity", Battery.capacity.toFixed(1) + " / " + Battery.designCapacity.toFixed(1) + " Wh"]]
                       .concat(Battery.cycles >= 0 ? [["Charge cycles", Battery.cycles.toString()]] : [])

                Item {
                    id: line

                    required property var modelData

                    width: parent.width
                    height: lineLabel.height

                    Text {
                        id: lineLabel

                        text: line.modelData[0]
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSmall
                        font.weight: Theme.fontWeight
                    }

                    Text {
                        anchors.right: parent.right
                        text: line.modelData[1]
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSmall
                        font.weight: Theme.fontWeight
                    }
                }
            }
        }
    }

    // 3. Power profile
    Column {
        width: parent.width
        topPadding: Theme.cardSectionGap
        spacing: Theme.cardLabelGap

        Text {
            text: "Power profile"
            color: Theme.textMuted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall
            font.weight: Theme.fontWeight
        }

        // The grid runs to `rowCardInset` from the card's edge, like list rows.
        Row {
            id: tiles

            readonly property real bleed: Theme.cardPadding - Theme.rowCardInset

            x: -tiles.bleed
            spacing: Theme.tileGap

            Repeater {
                model: Battery.profiles

                ProfileTile {
                    required property string modelData

                    width: (root.width + 2 * tiles.bleed - (Battery.profiles.length - 1) * Theme.tileGap) / Battery.profiles.length
                    icon: root.tileIcons[modelData]
                    label: root.tileLabels[modelData]
                    selected: Battery.profile === modelData
                    onClicked: Battery.setProfile(modelData)
                }
            }
        }
    }
}
