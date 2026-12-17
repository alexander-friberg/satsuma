pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

// Body of the notification card (cards.md → Notifications; v2 spec §7, #96): tiles
// newest first, scrolling after `notificationVisible`, dismiss by hover x. "Clear
// all" is in the title row (CardHost). Nothing unread: the empty state, a bell and
// "No notifications".
// An item's line is the summary, then the body after ": " when both are set.
Item {
    id: root

    // Line under the app name (pure, for tests).
    function lineOf(summary: string, body: string): string {
        return summary !== "" && body !== "" ? summary + ": " + body : summary + body;
    }

    readonly property bool empty: Notifications.unread === 0

    implicitWidth: Theme.cardWidth - 2 * Theme.cardPadding
    width: implicitWidth
    height: root.empty ? emptyState.height : list.height

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    ListView {
        id: list

        // Items added after the first layout slide in; the ones already there don't.
        property bool ready: false

        visible: !root.empty
        width: parent.width
        // About `notificationVisible` items, then scroll (items differ in height).
        height: count > Theme.notificationVisible ? contentHeight / count * Theme.notificationVisible : contentHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: Notifications.list
        Component.onCompleted: Qt.callLater(() => list.ready = true)

        delegate: NotificationItem {
            id: item

            required property var model
            required property int index

            width: ListView.view.width
            icon: item.model.glyph
            appName: item.model.appName
            age: Notifications.ageOf(item.model.time, clock.date.getTime())
            body: root.lineOf(item.model.summary, item.model.body)
            last: item.index === list.count - 1
            onDismissed: Notifications.dismiss(item.model.id)
            Component.onCompleted: {
                if (list.ready)
                    item.enter();
            }
        }
    }

    Column {
        id: emptyState

        visible: root.empty
        width: parent.width
        topPadding: Theme.emptyStatePadding
        bottomPadding: Theme.emptyStatePadding
        spacing: Theme.emptyStateGap

        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: "bell"
            size: Theme.iconEmpty
            color: Theme.textTertiary
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "No notifications"
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
            font.weight: Theme.fontWeight
        }
    }
}
