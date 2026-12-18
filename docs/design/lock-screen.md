# Lock screen

No mockup: designed from the tokens (Alex approved, #76), restyled with v2 parts in
#101 (v2/README.md Q4). Built in
`shell/modules/LockScreen.qml` and `shell/components/LockContent.qml`.

## Behavior

- A Wayland session lock (`WlSessionLock`) on **every** monitor. Nothing else (bars,
  cards, overlay) is shown or reachable while it is up.
- Locked by the power card's Lock (`Config.lockCommand`, the `satsuma lock` IPC
  call). It ends only when PAM (`Config.lockPamService`, default `login`) accepts the
  password.
- Enter checks the password; the field takes no input while PAM checks. A wrong
  password clears the field (also if PAM can't start) and its placeholder says "Wrong password" ("Too many
  tries" when PAM gives up, "Couldn't check the password" on a PAM error). Esc clears
  the field.
- If the shell dies while locked, Hyprland keeps the session locked; with
  `misc.allow_session_lock_restore` (hypr/satsuma.lua) a restarted shell takes the
  lock over once `satsuma lock` is called again (a new shell starts unlocked).
  Hyprland has no force-unlock. Recovery from a TTY (Ctrl+Alt+F2):
  `WAYLAND_DISPLAY=wayland-1 qs -p ~/projects/satsuma/shell -d`, then
  `qs -p ~/projects/satsuma/shell ipc call satsuma lock`; back on the session's TTY,
  type the password.
- No open or close animation: the protocol shows the lock at once, and unlocking
  must not wait on one.

## Layout

| Element | Spec |
|---|---|
| Background | `Config.wallpaper` (cropped to fill; the wallpaper picked in waypaper, else `Config.defaultWallpaper`, #121), or `scrim` when unset; the active state's Backdrop over it (`wallpaperDim` + bottom `scrim` gradient) |
| Clock | The active clock: `HH:mm`, `fontClockLarge` 44 / `fontWeightLight` 300, `textPrimary`, centred, its centre at `lockClockY` 0.35 of the screen height (#101; was 64) |
| Date | `ddd d MMM`, `fontBody` 12, `textSecondary`, centred; its baseline `clockBaselineBottom` − `dateBaselineBottom` (24) below the clock's, as in the active bar (#101) |
| Password field | The v2 search field (`SearchField`, the launcher's width `launcherWidth` − 2 × `launcherPadding`) with the `lock` glyph, dots, placeholder "Password"; centred, `lockGap` 48 below the date, on a `glassFill` pill of its own shape (#101). Not in a card, so the pill shape applies. |

## Testing

`qs -p shell ipc call satsuma previewLock` shows the same content in an ordinary
overlay window on the primary monitor: nothing is locked and no password is checked;
Enter, Esc or the same call closes it.
