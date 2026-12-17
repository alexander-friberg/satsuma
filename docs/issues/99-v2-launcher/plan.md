# #99 — feat(launcher): v2 launcher

Issue: https://github.com/alexander-friberg/satsuma/issues/99
Branch: `feat/99-v2-launcher`

## Goal

The Spotlight-style launcher of v2 spec §8 / v2/context-launcher.png: glass card
640 wide, radius 20, padding 12, `shadowLauncher`, top at 22 %; the 44 search
field; `APPLICATIONS`; 40 px result rows with an app chip, name and kind; the
selected row's fill and `↵`; the key-hint footer under a separator.

## References

- docs/design/v2/README.md §8, v2/context-launcher.png; context-launcher.md; design
  doc §3.5.
- Tokens: changed `launcherTop` 0.22, `launcherHintGap` 16; new `radiusLauncher`,
  `launcherPadding`, `launcherLabelTop` / `Left` / `Bottom`, `launcherFooterGap`,
  `resultRowHeight`, `radiusResultRow`, `resultRowGap`; existing `shadowLauncher*`,
  `appChipSize`, `radiusChip`, `fontEmphasis`, `fontCaption`, `textTertiary`.
- Mockups to compare: v2/context-launcher.png.

## Approach

1. Tokens (tokens.md ↔ Theme.qml).
2. Card: `padding`, `cornerRadius`, `shadowY` / `shadowBlur` / `shadowColor`,
   `separated` (defaults: a card's).
3. New `AppChip.qml` (NotificationItem uses it too). ListRow `result` variant (40,
   radius 10, gap 12, app chip, name 14 / 500 while `selected`, kind tertiary, `↵`);
   RowList `result` passes it on, cursor and pitch follow.
4. Apps: `kind` = the desktop entry's generic name, else the category.
5. Launcher: the card's look, `APPLICATIONS` label, result rows, separator, footer.
6. Docs: context-launcher.md, components-extended.md, tokens.md.

## New dependencies

None.

## Edge cases to test

- Reload clean; lint clean; launcher opened by IPC vs the mockup.
- No results: the label hides, the footer stays.
- ↑/↓ moves the cursor and the `↵` / medium weight with it.

## Open questions

None.
