# #117 — feat(bar): keys 1–5 launch the arc apps

Issue: https://github.com/alexander-friberg/satsuma/issues/117
Branch: `feat/117-arc-number-keys`

## Goal

While the active state is open, keys 1–5 launch the arc's apps left → right, the same
as a click: launch, then close the overlay (Alex).

## References

- Design doc sections: §3.1 (close), §3.3 (arc launcher), §4.3
- Mockup files: `docs/design/bar-active.md` (interaction table)
- Tokens used: none (no visible change)
- Mockups to compare: none. Nothing on screen changes; check that the overlay still
  opens.

## Approach

1. `shell/modules/Overlay.qml`: the overlay already has the keyboard while active
   (`WlrKeyboardFocus.Exclusive`, Esc handled there). Add `Keys.onPressed`: key − `Key_1`
   gives the index into `Config.launcherApps`; launch with `Apps.launch` and
   `ShellState.close()`, as ArcLauncher's click does.
2. Docs: design doc §3.1 and §3.3, bar-active.md interaction table, ArcLauncher header.

## New dependencies

None.

## Edge cases to test

- A card is open: the card has the keyboard; the overlay also ignores 1–5 then.
- Empty slot (`settings` is `""` until set): nothing happens, the overlay stays.
- Keypad digits: `Qt.Key_1`… are the same key codes (with the keypad modifier), so they
  work too.
- Other keys: not accepted, so nothing else changes.
- Inactive state: the overlay has no keyboard, so no key does anything.

## Open questions

None.
