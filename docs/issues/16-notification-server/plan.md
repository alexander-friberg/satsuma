# #16 — feat(services): notification server

Issue: https://github.com/alexander-friberg/satsuma/issues/16
Branch: `feat/16-notification-server`

## Goal

`shell/services/Notifications.qml`: a data-only singleton that is the desktop
notification server (org.freedesktop.Notifications): app name, glyph, summary,
body, time; unread count; dismiss one; clear all; floods without stalls.

## References

- Design doc sections: §3.3 (mail pill: unread badge, click opens the card), §3.7
  (replaces Mako), §2.5 (flood of 20+)
- Mockup files: `cards.md` → Notifications (+ empty), `components-extended.md` →
  Notification item (glyph, app name, age, body)
- Tokens used: none (data only)
- Mockups to compare (for `visual-check`): none (the card is #24)

## API checked against the installed Quickshell 0.3.2

`quickshell-service-notifications.qmltypes`: `NotificationServer` (`keepOnReload`,
`bodySupported`, `bodyMarkupSupported`, `actionsSupported`, `imageSupported`,
signal `notification`); `Notification` (`id`, `tracked`, `appName`, `desktopEntry`,
`summary`, `body`, `dismiss()`, signal `closed`).

## Approach

1. `shell/config/Config.qml`: `notificationLimit` 50.
2. `shell/services/Notifications.qml`: `list` (ListModel, newest first: id, appName,
   glyph, summary, body, time), `unread` (= rows held), `dismiss(id)`, `clearAll()`.
   Rows are inserted, not rebuilt, so a flood doesn't re-create the card's
   delegates. A replacement (same id) updates its row in place. Over the limit the
   oldest is dismissed. Pure `glyphOf(appName, desktopEntry)` (a Lucide glyph from
   assets/icons, default `mail`) and `ageOf(time, now)` ("now", "5m", "3h", "2d").
3. Tests on a **private D-Bus session** (`dbus-run-session`): the test shell owns
   the notification name there, and `notify-send` in the same session reaches it.
   Alex's running daemon is never stopped.

## Testing while another daemon owns the bus (acceptance criterion)

Only one notification server can own `org.freedesktop.Notifications`. On this
machine it's noctalia (Alex's current shell), not Mako.
- Without stopping anything: `dbus-run-session -- bash -c 'qs -p shell/ & sleep 2;
  notify-send test hello; wait'` (everything inside sees only the private bus).
- For real use: stop the other daemon first. Mako: `makoctl` has no stop; run
  `systemctl --user stop mako` if it runs as a user service, else `pkill -x mako`,
  and remove it from the Hyprland autostart. Check the owner with
  `busctl --user status org.freedesktop.Notifications`.

## New dependencies

None (`libnotify`'s `notify-send` for testing, already installed).

## Edge cases to test

- Flood of 25 in a burst: all received, limit enforced, no errors.
- Replacement (`notify-send -r`): row updated, not duplicated.
- Dismiss one, clear all: rows and server state cleared.
- No app name: shown as "Notification".

## Open questions

None blocking. Agent decisions (Alex's standing instruction, 2026-12-16):
1. "Unread" = notifications held in the center; they stay until dismissed (no
   separate read state; cards.md shows "All caught up" when empty).
2. No popups: the design has none (only the badge and the card).
3. Actions, images and markup not advertised (the item shows none of them).
4. `notificationLimit` 50; glyph mapping by app name; age format as above.
5. Switching Alex's session from noctalia to Satsuma is not part of this issue.
