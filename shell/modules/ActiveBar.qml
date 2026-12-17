pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.theme

// Active state, bottom row (bar-active.md → Layout): left the battery's place and
// the mail pill, right the quick-settings pill and the power pill, all centred on
// one line `marginBottom` above the screen bottom. The battery glyph, the clock and
// the arc belong to the bar (BarScene): they move between states (#86). Quick
// settings is its own module (#22). Clicks open cards: battery (#30), mail with the
// unread badge (#24), power (#29).
Item {
    id: root

    // A screen-sized item: cards are placed in screen coordinates (CardHost).
    required property Item screenSpace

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

        // The battery's place (the bar draws the glyph, which moves here); keeps the
        // mail pill in place when there is no battery. Click: the battery card above
        // it (again: closes it); not clickable without a battery.
        Item {
            id: battery

            width: Theme.batterySmallWidth
            height: Theme.batterySmallHeight
            anchors.verticalCenter: parent.verticalCenter

            MouseArea {
                anchors.fill: parent
                enabled: Battery.present
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (ShellState.card === "battery") {
                        ShellState.closeCard();
                        return;
                    }
                    const p = battery.mapToItem(root.screenSpace, battery.width / 2, 0);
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
                    const p = mail.mapToItem(root.screenSpace, mail.width / 2, 0);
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

            screenSpace: root.screenSpace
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
                const p = power.mapToItem(root.screenSpace, power.width / 2, 0);
                ShellState.openCard("power", p.x, p.y);
            }
        }
    }
}
