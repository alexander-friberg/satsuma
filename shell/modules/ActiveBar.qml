pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Active state, bottom row (bar-active.md → Layout): left the large battery and the
// mail pill, right the quick-settings pill and the power pill, all centred on one
// line `marginBottom` above the screen bottom. The clock and arc in the middle belong
// to the overlay (they move between states). Quick settings is its own module (#22).
// Clicks open cards: battery (#30), mail with the unread badge (#24), power (#29).
Item {
    id: root

    // Where a card for `kind` opens (top centre of its pill, in this item), for cards
    // asked for by key (#32): power on the power pill, the rest on quick settings.
    function anchorOf(kind: string): point {
        const item = kind === "power" ? power : quick;
        return item.mapToItem(root, item.width / 2, 0);
    }

    implicitHeight: Theme.pillHeight

    Row {
        anchors.left: parent.left
        anchors.leftMargin: Theme.marginX
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.gapBatteryMail

        // Keeps the mail pill in place when there is no battery. Click: the battery
        // card above it (again: closes it); not clickable without a battery.
        Item {
            id: battery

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

            MouseArea {
                anchors.fill: parent
                enabled: Battery.present
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (ShellState.card === "battery") {
                        ShellState.closeCard();
                        return;
                    }
                    // Window coordinates are screen coordinates (full-screen overlay).
                    const p = battery.mapToItem(null, battery.width / 2, 0);
                    ShellState.openCard("battery", p.x, p.y);
                }
            }
        }

        // Mail: click opens the notification card above it (again: closes it).
        Item {
            width: mail.width
            height: mail.height
            anchors.verticalCenter: parent.verticalCenter

            Pill {
                id: mail

                size: "narrow"
                onScrim: true
                icon: "mail"
                onClicked: {
                    if (ShellState.card === "notifications") {
                        ShellState.closeCard();
                        return;
                    }
                    // Window coordinates are screen coordinates (full-screen overlay).
                    const p = mail.mapToItem(null, mail.width / 2, 0);
                    ShellState.openCard("notifications", p.x, p.y);
                }
            }

            // The ring cuts the badge out over the bar's dark scrim.
            Badge {
                host: mail
                count: Notifications.unread
                ringColor: Theme.scrim
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.marginX
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.gapPills

        QuickSettings {
            id: quick
        }

        // Power: click opens the power card above it (again: closes it; #29).
        Pill {
            id: power

            size: "narrow"
            onScrim: true
            icon: "power"
            onClicked: {
                if (ShellState.card === "power") {
                    ShellState.closeCard();
                    return;
                }
                // Window coordinates are screen coordinates (full-screen overlay).
                const p = power.mapToItem(null, power.width / 2, 0);
                ShellState.openCard("power", p.x, p.y);
            }
        }
    }
}
