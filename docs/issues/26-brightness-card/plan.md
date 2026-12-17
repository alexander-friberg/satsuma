# #26 — feat(cards): brightness card

Issue: https://github.com/alexander-friberg/satsuma/issues/26
Branch: `feat/26-brightness-card`

## Goal

The brightness card's body: brightness slider, "Night mode" switch, and the warmth
slider shown only while night mode is on, with an enter / exit animation.

## References

- Design doc §1.3, §3.3, §3.4; cards.md → Brightness; components-extended.md → Slider;
  components.md → Switch
- Services: `Brightness` (#13: `present`, `level`, `nightMode`, `warmth`, `setLevel`,
  `toggleNightMode`, `setWarmth`); card host (#23)
- Tokens used: `cardItemGap` (#25), `cardWidth`, `cardPadding`, `fontLabel`, `text`,
  `durNormal`, `easeEnter` / `overshoot`, `easeExit`. No new tokens.
- Mockups to compare: cards.png (Brightness)

## Approach

1. `shell/modules/BrightnessCard.qml`: compact Slider (`sun`, value) →
   `Brightness.setLevel`, disabled without a backlight; "Night mode" row with a
   compact Switch → `toggleNightMode`; the warmth Slider (`moon`, value) →
   `setWarmth`, inside a box whose height (gap + slider) and opacity follow `reveal`
   0 → 1 while night mode is on: durNormal, easeEnter on, easeExit off (one
   Transition per direction).
2. `CardHost.qml`: the `brightness` kind loads it.

## New dependencies

None.

## Edge cases to test

- Night mode off → on → off: the slider opens and collapses, the card resizes.
- No backlight (desktop): brightness slider disabled; night mode still works.
- reducedMotion: durNormal is 0, the slider appears and goes at once.

## Open questions

None. The mockup's line "Warmth slider only shows while night mode is on." is read as
an annotation, not UI (agent decision, Alex to confirm).
