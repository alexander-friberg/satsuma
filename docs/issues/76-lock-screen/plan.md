# #76 — feat(shell): Satsuma lock screen

Issue: https://github.com/alexander-friberg/satsuma/issues/76
Branch: `feat/76-lock-screen`

## Goal

Satsuma's own lock screen: a session lock on every monitor with the clock, a password
field and the dimmed wallpaper, designed from the tokens (Alex, Q1 ok on #76).

## References

- satsuma-design.md → Power row; cards.md → Power card (#29)
- components-extended.md → Search field; bar-active.md → Background (Backdrop)
- Quickshell 0.3.2 qmltypes: `WlSessionLock`, `WlSessionLockSurface`
  (Quickshell.Wayland), `PamContext`, `PamResult`, `PamError` (Quickshell.Services.Pam)
- Hyprland stubs: `misc.allow_session_lock_restore`
- Tokens used: `scrim`, `wallpaperDim`, `text`, `textMuted`, `fontClockLarge`, the
  search-field tokens; new `lockClockY` 0.35 and `lockGap` 48 (agent decision, no
  mockup).
- Mockups: none; compare with overview.png / bar-active.png for the clock and the
  backdrop, context-launcher.png for the field.

## Approach

1. Tokens `lockClockY`, `lockGap` (tokens.md + Theme.qml).
2. Config: `lockCommand` → `satsuma lock` IPC; `lockPamService` "login"; `wallpaper`
   "" (nothing sets one yet).
3. ShellState: `locked`, `lock()`, `lockPreview`. shell.qml: IPC `lock`,
   `previewLock`; `LockScreen {}`.
4. `components/LockContent.qml`: background, Backdrop, clock, password field;
   `submitted`, `cancelled`, `fail()`, `reset()`.
5. `modules/LockScreen.qml`: `WlSessionLock` bound to `ShellState.locked`, one surface
   per monitor; PAM checks the password; success unlocks, failure → field cleared and
   reason shown. A preview window (ordinary overlay layer, primary monitor) for testing.
6. hypr/satsuma.lua: `misc.allow_session_lock_restore = true`.
7. docs/design/lock-screen.md; the design doc's Power row links it.

## New dependencies

None: Quickshell's Wayland and Pam modules ship with it; PAM service `login` exists.

## Edge cases to test

- Preview: clock and field placed as specced; Enter / Esc / the IPC call close it.
- Several monitors: a lock surface on each (protocol: one per output).
- Wrong password → "Wrong password", field cleared, retry works; the field is ready
  again on the next lock after a successful unlock.
- Shell dies while locked → session stays locked, restart takes it over.

## Open questions

None (Q1 answered). Agent decisions recorded in the devlog.
