pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

// Desktop notification server (design doc §3.3: mail pill with the unread count,
// click opens the notification card; §3.7: replaces Mako). Data only: no visuals.
//
// Only one notification server can own the bus: while another one (Mako, or the
// current shell) runs, this one gets nothing. Every notification stays in the
// center until dismissed, so `unread` is the number held.
Singleton {
    id: root

    // A new notification (not a replacement) was added at the top of `list`: the
    // popups show it (#119). `removed` fires when one leaves the center.
    signal arrived(int id)
    signal removed(int id)

    // Newest first. Roles: id, appName, glyph, summary, body, time (ms since epoch),
    // critical (urgency Critical: its popup stays until dismissed, #119).
    // A ListModel, so a flood inserts rows instead of rebuilding the list.
    readonly property ListModel list: ListModel {}
    readonly property int unread: root.list.count

    // id → Notification, to dismiss through the server.
    property var live: ({})

    function dismiss(id: int): void {
        const n = root.live[id];
        if (n)
            n.dismiss(); // `closed` removes the row
        else
            root.remove(id);
    }

    function clearAll(): void {
        for (const id of Object.keys(root.live))
            root.live[id].dismiss();
        // Anything still listed (no live object) goes too, with its signal.
        while (root.list.count > 0)
            root.remove(root.list.get(0).id);
    }

    function remove(id: int): void {
        delete root.live[id];
        for (let i = 0; i < root.list.count; i++) {
            if (root.list.get(i).id === id) {
                root.list.remove(i);
                root.removed(id);
                return;
            }
        }
    }

    // The row for `id`, or null.
    function find(id: int): var {
        for (let i = 0; i < root.list.count; i++) {
            if (root.list.get(i).id === id)
                return root.list.get(i);
        }
        return null;
    }

    // One line for a tile: "summary: body", or whichever is set. Pure, for tests.
    function lineOf(summary: string, body: string): string {
        return summary !== "" && body !== "" ? summary + ": " + body : summary + body;
    }

    function update(id: int, role: string, value: string): void {
        for (let i = 0; i < root.list.count; i++) {
            if (root.list.get(i).id === id) {
                root.list.setProperty(i, role, value);
                root.list.setProperty(i, "time", Date.now());
                return;
            }
        }
    }

    // Lucide glyph for a notification (assets/icons). Pure, for tests.
    function glyphOf(appName: string, desktopEntry: string): string {
        const s = (appName + " " + desktopEntry).toLowerCase();
        return /spotify|music|rhythmbox|mpd|player/.test(s) ? "music"
             : /download|transmission|qbittorrent|torrent/.test(s) ? "download"
             : /terminal|kitty|alacritty|foot|wezterm|ghostty/.test(s) ? "terminal"
             : /firefox|chrom|brave|browser|zen/.test(s) ? "globe"
             : /bluetooth|blueman/.test(s) ? "bluetooth"
             : /network|nm-applet|wifi/.test(s) ? "wifi"
             : /battery|power|upower/.test(s) ? "battery"
             : /discord|telegram|signal|slack|whatsapp|kdeconnect|phone/.test(s) ? "smartphone"
             : "mail";
    }

    // "now", "5m", "3h", "2d". Pure, for tests.
    function ageOf(time: real, now: real): string {
        const min = Math.floor(Math.max(0, now - time) / 60000);
        return min < 1 ? "now"
             : min < 60 ? min + "m"
             : min < 1440 ? Math.floor(min / 60) + "h"
             : Math.floor(min / 1440) + "d";
    }

    NotificationServer {
        id: server

        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: false
        imageSupported: false

        onNotification: n => {
            n.tracked = true;
            root.live[n.id] = n;
            n.closed.connect(() => root.remove(n.id));
            // A replacement (same id, e.g. a track change) updates this object
            // instead of arriving as a new notification.
            n.summaryChanged.connect(() => root.update(n.id, "summary", n.summary));
            n.bodyChanged.connect(() => root.update(n.id, "body", n.body));
            root.list.insert(0, {
                id: n.id,
                appName: n.appName || "Notification",
                glyph: root.glyphOf(n.appName, n.desktopEntry),
                summary: n.summary,
                body: n.body,
                time: Date.now(),
                critical: n.urgency === NotificationUrgency.Critical
            });
            root.arrived(n.id);
            while (root.list.count > Config.notificationLimit) {
                const old = root.list.get(root.list.count - 1).id;
                const o = root.live[old];
                root.remove(old);
                if (o)
                    o.dismiss();
            }
        }
    }
}
