pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Body of the battery card (cards.md → Battery; v2 spec §7, #96). The percentage is
// in the title row (CardHost).
// 1. Charge: the v2 glyph (one fill bar, `batteryLow` under 15%), a bolt while
//    charging, then the time ("3 h 40 min remaining", "… to full").
// 2. `HEALTH`: "Maximum capacity" and its percentage, a meter, then capacity and
//    cycles; hidden when the hardware doesn't report health, cycles only when
//    counted.
// 3. `POWER MODE`: a segmented control, Saver / Balanced / Perform
//    (power-profiles-daemon).
// Sections are split by separators. The card only opens with a battery (ActiveBar).
Column {
    id: root

    // "3 h 40 min remaining", "1 h 5 min to full", "Fully charged", or "" when
    // unknown (pure, for tests).
    function timeText(charging: bool, full: bool, toEmpty: real, toFull: real): string {
        if (full)
            return "Fully charged";
        const s = charging ? toFull : toEmpty;
        if (s <= 0)
            return "";
        const h = Math.floor(s / 3600);
        const m = Math.round((s % 3600) / 60);
        return (h > 0 ? h + " h " : "") + m + " min " + (charging ? "to full" : "remaining");
    }

    readonly property var profileLabels: ({ "power-saver": "Saver", balanced: "Balanced", performance: "Perform" })

    width: Theme.cardWidth - 2 * Theme.cardPadding

    // 1. Charge
    Row {
        spacing: Theme.batteryCardGap

        BatteryIcon {
            anchors.verticalCenter: parent.verticalCenter
            level: Battery.level
            low: Battery.low
        }

        // Charging: the bolt, as in the compact status (battery-charging).
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: Battery.charging
            name: "zap"
            size: Theme.iconRow
            color: Theme.textSecondary
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            text: root.timeText(Battery.charging, Battery.full, Battery.timeToEmpty, Battery.timeToFull)
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
            font.weight: Theme.fontWeight
        }
    }

    // 2. Health
    Column {
        visible: Battery.health >= 0
        width: parent.width

        // Separator, `cardSectionGap` either side.
        Separator {
            width: parent.width
            gapAbove: Theme.cardSectionGap
            gapBelow: Theme.cardSectionGap
        }

        SectionLabel {
            bottomPadding: Theme.cardLabelGap
            text: "Health"
        }

        Column {
            width: parent.width
            spacing: Theme.cardLineGap

            Repeater {
                // [label, value, meter under it]; cycles only when the hardware counts them.
                model: [["Maximum capacity", Math.round(Battery.health * 100) + "%", true],
                        ["Capacity", Battery.capacity.toFixed(1) + " / " + Battery.designCapacity.toFixed(1) + " Wh", false]]
                       .concat(Battery.cycles >= 0 ? [["Cycles", Battery.cycles.toString(), false]] : [])

                // A "label … value" line in `fontBody` (label `textSecondary`, value
                // `textPrimary`, right), the health meter under the first.
                Column {
                    id: line

                    required property var modelData

                    width: parent.width
                    spacing: Theme.cardLineGap

                    Item {
                        width: parent.width
                        height: lineLabel.height

                        Text {
                            id: lineLabel

                            text: line.modelData[0]
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontBody
                            font.weight: Theme.fontWeight
                        }

                        Text {
                            anchors.right: parent.right
                            text: line.modelData[1]
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontBody
                            font.weight: Theme.fontWeight
                        }
                    }

                    Meter {
                        visible: line.modelData[2]
                        width: parent.width
                        value: Battery.health
                    }
                }
            }
        }
    }

    // 3. Power mode
    Column {
        visible: Battery.profiles.length > 0
        width: parent.width

        // Separator, `cardSectionGap` either side.
        Separator {
            width: parent.width
            gapAbove: Theme.cardSectionGap
            gapBelow: Theme.cardSectionGap
        }

        SectionLabel {
            bottomPadding: Theme.cardLabelGap
            text: "Power mode"
        }

        SegmentedControl {
            width: parent.width
            labels: Battery.profiles.map(p => root.profileLabels[p] ?? p)
            currentIndex: Battery.profiles.indexOf(Battery.profile)
            onSelected: i => Battery.setProfile(Battery.profiles[i])
        }
    }
}
