# #23 — feat(cards): card placement and pressed state

Issue: https://github.com/alexander-friberg/satsuma/issues/23
Branch: `feat/23-card-placement`

## Goal

Shared logic for opening cards from the active bar: the `satsuma-card` surface, the
placement rule, one card at a time, the pressed ring, closing on outside click / Esc.

## References

- Design doc §3.3, §3.4, §4.3; cards.md → Placement; context-volume-card.md;
  components.md → Card
- Tokens used: `cardOffset`, `marginX`, `outlineInBar`, `cardWidth` (via Card).
  **New** (values from context-volume-card.md, which had no tokens for them):
  `pressedRing` 52, `pressedRingStroke` 3.
- Mockups to compare: context-volume-card.png

## Approach

1. `ShellState`: `card` (kind, "" = none), `cardCentreX`, `cardBottom`;
   `openCard(kind, centreX, top)` (bottom = top − `cardOffset`), `closeCard()`;
   closing the overlay closes the card.
2. `shell/modules/CardHost.qml`: a full-screen `satsuma-card` PanelWindow on the
   primary screen, layer Overlay (above the overlay), input mask = the card only,
   keyboard Exclusive while a card is open (Esc closes it). Places a `Card` centred on
   the opener, clamped to `marginX`, growing from the opener. Switching: close
   (exit animation), then open the new kind on `closed`, both at `durFast` (Card's
   `switching`), so the sequence is 300 ms ≤ `durMax`; plain open / close keep
   `durNormal`. Body: title only until the
   cards' issues (#25–#28).
3. `Overlay.qml`: empty-space click and Esc close the open card first, else the
   overlay (the card surface takes input only over the card, so these clicks reach the
   overlay and the pills stay clickable while a card is open).
4. `shell/components/PressedRing.qml` (+ components.md); `QuickSettings.qml`:
   right-click opens that icon's card centred on the pill (again: closes it), and the
   ring shows on the icon whose card is open.

## New dependencies

None.

## Edge cases to test

- Card near a screen edge is clamped to `marginX`.
- Opening another card: exit, then enter. Closing the overlay closes the card.
- Esc / outside click close the card but leave the overlay open.
- reducedMotion: Card's own animations are zeroed (#5).

## Open questions

None. Decisions confirmed by Alex ("I confirm all", 2026-12-17): outside click /
Esc close only the card, not the overlay; right-clicking the same icon again closes
its card. Fast switch: agent decision (reviewer: exit + enter at durNormal = 500 ms
> durMax).
