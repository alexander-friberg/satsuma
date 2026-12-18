pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Active state, bottom row (bar-active.md → Layout; v2 spec §4, #98): left the
// battery pill (glyph + percentage; hidden without a battery) and the mail pill
// (icon + the unread count, no badge), right the quick-settings pill and the power
// pill. `marginX` from the screen edges, `gapPills` apart, in the `statusHeight` row
// `statusBottom` above the screen bottom (BarScene's lineY). The clock and the arc belong to the bar
// (BarScene). Clicks open cards: battery (#30), notifications (#24), power (#29);
// quick settings is its own module (#22).
Item {
    id: root

    // A screen-sized item: cards are placed in screen coordinates (CardHost).
    required property Item screenSpace

    // Where a card for `kind` opens (top centre of its opener, in this item), for
    // cards asked for by key (#32) or by a notification popup (#119): power,
    // notifications and battery on their pills, the rest on their quick-settings
    // segment.
    function anchorOf(kind: string): point {
        if (kind === "power")
            return power.mapToItem(root, power.width / 2, 0);
        if (kind === "notifications")
            return mail.mapToItem(root, mail.width / 2, 0);
        if (kind === "battery")
            return battery.mapToItem(root, battery.width / 2, 0);
        return quick.mapToItem(root, quick.centreOf(kind), 0);
    }

    // Open `kind`'s card above `item` (again: close it).
    function toggleCard(kind: string, item: Item): void {
        if (ShellState.card === kind) {
            ShellState.closeCard();
            return;
        }
        const p = item.mapToItem(root.screenSpace, item.width / 2, 0);
        ShellState.openCard(kind, p.x, p.y);
    }

    implicitHeight: Theme.pillHeight

    Row {
        anchors.left: parent.left
        anchors.leftMargin: Theme.marginX
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.gapPills

        Pill {
            id: battery

            visible: Battery.present
            width: Theme.pillBatteryWidth
            text: Math.round(Battery.level * 100) + "%"
            onClicked: root.toggleCard("battery", battery)

            BatteryIcon {
                width: Theme.batteryBarWidth + Theme.batteryBarNubGap + Theme.batteryBarNubWidth
                height: Theme.batteryBarHeight
                stroke: Theme.batteryBarStroke
                inset: Theme.batteryBarInset
                radius: Theme.batteryBarRadius
                nubWidth: Theme.batteryBarNubWidth
                nubHeight: Theme.batteryBarNubHeight
                nubGap: Theme.batteryBarNubGap
                boltSize: Theme.batteryBarBolt
                level: Battery.level
                low: Battery.low
                charging: Battery.charging
            }
        }

        // The count as text, hidden at 0 (v2 spec §4; agent decision).
        Pill {
            id: mail

            width: Theme.pillMailWidth
            icon: "mail"
            text: Notifications.unread > 0 ? Notifications.unread.toString() : ""
            onClicked: root.toggleCard("notifications", mail)
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.marginX
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.gapPills

        QuickSettings {
            id: quick

            screenSpace: root.screenSpace
        }

        Pill {
            id: power

            width: Theme.pillPowerWidth
            icon: "power"
            onClicked: root.toggleCard("power", power)
        }
    }
}
