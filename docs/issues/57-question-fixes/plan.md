# #57 — chore(tooling): allow open-questions.sh, anchor question header to comment start

Issue: https://github.com/alexander-friberg/satsuma/issues/57
Branch: `chore/57-question-fixes`

## Goal

Follow-ups from PR #56, asked for by Alex on 2026-12-16: autopilot runs
`scripts/open-questions.sh` without a permission prompt, and the question-header
match can only hit the start of a comment.

## References

- Design doc sections: §2.6 (permissions)
- docs/issues/55-question-check/ (plan, devlog)
- Tokens / mockups: none (tooling)

## Approach

1. `.claude/settings.json`: allow `Bash(scripts/open-questions.sh)` (no arguments; the
   script takes none and runs only read `gh` commands).
2. `scripts/open-questions.sh`: header regex `^` → `\A`.

## New dependencies

None.

## Edge cases to test

- A reply with a later line starting "Questions for Alex" is not a question comment.
- Live run: same classification as in #55 (#20 REPLIED, #9 #21 #31 #32 NOT ASKED).

## Open questions

None.
