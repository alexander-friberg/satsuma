# #93 — docs: v2 design spec

Issue: https://github.com/alexander-friberg/satsuma/issues/93
Branch: `docs/93-v2-design`

## Goal

Turn Alex's v2 mockups (`v2/`, 7 PNGs with spec panels) into a design spec, and
split the work into issues.

## References

- The 7 mockups (3840 × 2160, 2× the design canvas) with their written measurements.
- satsuma-design.md §1, §3, §5; tokens.md; the v1 mockup docs (to name what v2
  replaces and what it keeps).

## Approach

1. Move the mockups to `docs/design/v2/` with kebab-case names.
2. Write `docs/design/v2/README.md`: principles, new tokens, inactive bar, active
   bar, open / close, card components, every card, launcher, Hyprland, what stays
   from v1, agent decisions, open questions, issue table.
3. Open the issues #94–#101 (questions on #96, #100, #101 with `needs-alex`).
4. satsuma-design.md §5 points to v2.

Tokens are not added here: each implementation issue adds its own to tokens.md
(the spec lists them).

## New dependencies

None.

## Edge cases to test

- Every value in the spec is from a spec panel or measured on the 2× mockup and
  halved; ambiguous ones are listed as agent decisions.

## Open questions

Q1–Q4 in the spec, posted on #96, #100, #101.
