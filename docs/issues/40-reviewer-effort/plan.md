# #40 — chore(agents): run the reviewer at medium effort

Issue: https://github.com/alexander-friberg/satsuma/issues/40
Branch: `chore/40-reviewer-effort`

## Goal

Make reviews cheaper: the `reviewer` subagent runs at `effort: medium` instead of
the session's level.

## References

- Design doc sections: §2.2 step 5, §2.6
- Mockup files: none
- Tokens used: none
- Mockups to compare (for `visual-check`): none

## Approach

1. `.claude/agents/reviewer.md`: add `effort: medium` to the frontmatter. The model
   stays as it is (Alex, 2026-12-16: keep the gate strong, no `model: sonnet`).
   The checklist is unchanged.

## New dependencies

None.

## Edge cases to test

- The next review run (the plan commit of #7) starts and records a verdict as before.

## Open questions

None (decided by Alex on 2026-12-16: R1 medium, no model change, own chore PR).
