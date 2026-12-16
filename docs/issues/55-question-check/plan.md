# #55 — chore(tooling): autopilot checks open questions each run

Issue: https://github.com/alexander-friberg/satsuma/issues/55
Branch: `chore/55-question-check`

## Goal

Alex answers questions on issues while autopilot is away (e.g. "Ok to both" on #20).
Every autopilot run finds those answers, records them and unblocks the issue, using a
cheap subagent so the check costs few tokens.

## References

- Design doc sections: §2.2 (SOP), §2.6 (permissions), §6 (open questions)
- Skills: `autopilot`, `start-issue`; agent: `reviewer` (frontmatter pattern)
- Tokens / mockups: none (tooling)

## Approach

1. `scripts/open-questions.sh`: read-only `gh` (`issue list`, `issue view`, `pr list`).
   For each open `needs-alex` issue prints MERGE PENDING (open PR with branch `/<n>-`
   or title `(#<n>)`), NOT ASKED (no question comment), WAITING (no reply after it)
   or REPLIED followed by the question comment and every later comment.
2. `.claude/agents/question-checker.md`: `model: haiku`, `effort: low`, tools: Read
   only (no shell, so it can't change anything). Gets the REPLIED blocks in its
   prompt; reports per question ANSWERED (answer quoted verbatim) or UNCLEAR, and
   per issue ALL / PARTLY / NOT ANSWERED, in a fixed format.
3. `autopilot` skill: new step 2 "Check open questions" after Sync: run the script;
   run the checker only if something REPLIED. ALL ANSWERED → comment "Recorded: …",
   remove `needs-alex`, add `ready` if no branch exists yet. The answers go into the
   devlog / design doc §6 in that issue's next commit, through the review gate.
   PARTLY / NOT ANSWERED → keep the label, ask the rest again. NOT ASKED → listed
   for Alex, no questions posted.
4. Fixed header: `start-issue` §5 and the autopilot S1 report start question comments
   with `**Questions for Alex**`, numbering questions `Q1, Q2…`. Questions and replies
   both post from Alex's GitHub account, so the header is the only reliable marker.
5. Design doc §4.2 layout lists the script and the new agent. No settings.json
   change (see devlog): an allow rule for the script is Alex's call.

## New dependencies

None.

## Edge cases to test

- Run the checker against the live repo: #20 (answered "Ok to both") → ANSWERED with
  Q1 and Q5; an issue with an open PR (#34 via PR #54) → merge pending; issues with
  the label but no question comment (#9, #21, #31, #32) → NOT ASKED.
- Checker has no shell tool; the script runs only read `gh` commands.
- Checker on #20's REPLIED block → ALL ANSWERED, Q1 and Q5.

## Open questions

None (Alex asked for this in chat on 2026-12-16: Haiku or low effort, each run).
