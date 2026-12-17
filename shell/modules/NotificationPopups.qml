pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services
import qs.theme

// Notification popups (#119; Alex: top-right, a tile on glass, 5 s, stacked): each
// new notification shows as a glass NotificationItem top-right on the primary
// monitor, `marginX` from the right edge and just under the dots' strip
// (`reservedTop`), `notificationTileGap` apart, newest on top. At most
// `Config.notificationPopupMax`: a newer one pushes the oldest off the stack (it stays
// in the center). Each goes after `Config.notificationPopupTimeout` (hover pauses
// it; critical ones stay). Click: the notification card; x: dismissed from the
// center too. Nothing pops up while the active state is up, which clears the stack
// (the card shows them all), or while locked.
//
// Quickshell's type info marks PanelWindow uncreatable (it's created through a
// QML wrapper), hence the lint exception on that line.
Scope {
    id: root

    // Popups now on the stack, newest first: { id, glyph, appName, line, time,
    // critical, leaving }. The text is copied at arrival, so a tile keeps it while it
    // collapses after the center has let go. `leaving`: on its way out (gone from the
    // center, or pushed off the stack); the tile collapses, then its row is dropped.
    ListModel {
        id: popups
    }

    // Suppressed while the active state, its cards or the lock are up.
    readonly property bool quiet: ShellState.overlayUp || ShellState.locked

    function indexOf(id: int): int {
        for (let i = 0; i < popups.count; i++) {
            if (popups.get(i).id === id)
                return i;
        }
        return -1;
    }

    function drop(id: int): void {
        const i = root.indexOf(id);
        if (i >= 0)
            popups.remove(i);
    }

    onQuietChanged: {
        if (root.quiet)
            popups.clear();
    }

    Connections {
        target: Notifications

        function onArrived(id: int): void {
            if (root.quiet)
                return;
            const row = Notifications.find(id);
            if (!row)
                return;
            popups.insert(0, {
                id: id,
                glyph: row.glyph,
                appName: row.appName,
                line: Notifications.lineOf(row.summary, row.body),
                time: row.time,
                critical: row.critical,
                leaving: false
            });
            // Past the limit, the oldest staying ones collapse off the stack.
            let staying = 0;
            for (let i = 0; i < popups.count; i++) {
                if (popups.get(i).leaving)
                    continue;
                staying++;
                if (staying > Config.notificationPopupMax)
                    popups.setProperty(i, "leaving", true);
            }
        }

        // Gone from the center (the x, the card, "Clear all", closed by the app): the
        // tile collapses, then `dismissed` drops it.
        function onRemoved(id: int): void {
            const i = root.indexOf(id);
            if (i >= 0)
                popups.setProperty(i, "leaving", true);
        }
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Variants {
        model: Quickshell.screens

        PanelWindow { // qmllint disable uncreatable-type
            id: window

            required property ShellScreen modelData

            screen: window.modelData
            visible: Workspaces.isPrimary(window.modelData) && popups.count > 0
            anchors {
                top: true
                right: true
            }
            // From the screen's top edge, over the dots' reserved strip; the stack
            // starts below it.
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: Theme.cardWidth + Theme.marginX
            implicitHeight: Theme.reservedTop + Math.max(1, stack.height)
            color: "transparent"
            mask: Region { item: stack }
            WlrLayershell.namespace: "satsuma-popup"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            Column {
                id: stack

                y: Theme.reservedTop
                width: Theme.cardWidth

                // Only the primary monitor's window builds tiles, so one timer and
                // one hover decide.
                Repeater {
                    model: Workspaces.isPrimary(window.modelData) ? popups : null

                    NotificationItem {
                        id: item

                        required property int id
                        required property int index
                        required property string glyph
                        required property string line
                        required property real time
                        required property bool critical
                        required property bool leaving
                        // The tile's own property, filled from the model row.
                        required appName

                        width: Theme.cardWidth
                        glass: true
                        icon: item.glyph
                        age: Notifications.ageOf(item.time, clock.date.getTime())
                        body: item.line
                        last: item.index === popups.count - 1
                        onClicked: ShellState.toggleCard("notifications")
                        onCloseClicked: Notifications.dismiss(item.id)
                        onLeavingChanged: {
                            if (item.leaving)
                                item.dismiss();
                        }
                        onDismissed: root.drop(item.id)
                        Component.onCompleted: item.enter()

                        // Leaves on its own after the timeout, not while hovered;
                        // critical ones wait for the x.
                        Timer {
                            interval: Config.notificationPopupTimeout
                            running: !item.hovered && !item.critical && !item.leaving
                            onTriggered: item.dismiss()
                        }
                    }
                }
            }
        }
    }
}
