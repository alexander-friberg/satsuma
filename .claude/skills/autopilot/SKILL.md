---
name: autopilot
description: Run Satsuma development hands-off - pick the next ready issue, take it through the whole SOP, open the PR and continue until something needs Alex. Use only when Alex explicitly asks to start autopilot (e.g. "/autopilot" or "run autopilot").
---

# Autopilot

Work through ready issues on your own, following the SOP (`satsuma-design.md` §2.2)
exactly, and stop **only** at the stop points below. Alex may be away: everything you
do must be readable afterwards from the issue comments, devlogs and PRs.

## The loop

1. **Sync.** `git switch main && git pull --ff-only`. Make sure the working tree is
   clean; if not, stop (stop point S6).
2. **Check open questions.** Run `scripts/open-questions.sh` (read-only `gh`). It
   prints one line per open `needs-alex` issue:
   - **MERGE PENDING / WAITING:** nothing to do.
   - **NOT ASKED:** don't post questions on your own; list these issues in your next
     report so Alex can answer or relabel them.
   - **REPLIED** (followed by the comments): only if there is at least one, run the
     `question-checker` subagent (Haiku, low effort, no shell) with all REPLIED blocks
     pasted into its prompt, and act per issue on its report:
     - **ALL ANSWERED:** comment `Recorded: Q<k> → <answer>` for each on the issue,
       remove `needs-alex`, and add `ready` unless the issue already has a branch (then
       it stays `in-progress` and you resume it). The answers go into the issue's
       devlog, and into design doc §6 if they settle one of those questions, in that
       issue's next commit (normally its plan commit), through the review gate.
     - **PARTLY / NOT ANSWERED:** keep `needs-alex`; record the answered ones the same
       way and ask the rest again in one comment with the `**Questions for Alex**`
       header, saying why each is unclear.
   Mention what changed in your next report to Alex.
3. **Pick an issue.**
   ```sh
   gh issue list --state open --label ready --search "sort:created-asc" \
     --json number,title,labels
   ```
   Take the oldest `ready` issue that has no `needs-alex`, `blocked` or `in-progress`
   label and no open PR. If its body says "depends on #N" and #N is still open,
   skip it. None left: stop (S7).
4. **Start it** with the `start-issue` skill. Questions in the plan → S1.
5. **Implement** step by step from `plan.md`, using `quickshell-qml` and/or
   `hyprland-lua`. Commit in small steps (stage → reviewer → commit); push the branch
   after each commit.
6. **Visual check** with `visual-check` if anything visible changed.
7. **Test** against Definition of done §2.5, edge cases included.
8. **Open the PR** with `open-pr` and ask for the merge (S2).
9. After Alex merges (or says go on without merging; only for issues that don't
   depend on this one), go back to 1.

Before each new step, re-read the current issue's `plan.md`: you may be resuming in a
fresh context.

## Stop points: stop, report, wait

| | When | What to do |
|---|---|---|
| **S1** | Anything unclear or undefined; the issue touches design doc §6; a token or mockup is missing; a decision isn't in the docs | Comment the exact question(s) on the issue under a `**Questions for Alex**` header (numbered Q1, Q2…, each with your proposal), label `needs-alex`, report to Alex. |
| **S2** | PR is open | Ask "Merge into main?" (open-pr §3). Never merge without an explicit yes. |
| **S3** | Reviewer returned CHANGES REQUIRED **3 times in a row** on the same change, or you disagree with a finding | Stop. Summarize the findings and what you tried. Never work around the gate. |
| **S4** | A new system package is needed, or anything needs `sudo` | Say which package and why; Alex installs it. |
| **S5** | Something would touch files outside the repo, Alex's live config, or needs a permission prompt you can't justify from the plan | Explain and ask. |
| **S6** | Unexpected state: dirty tree, merge conflict, failing `main`, a hook or permission error you don't understand, the same command failing twice | Describe what you saw; don't "fix" history or force anything. |
| **S7** | No `ready` issues left | Report what was done in this run. |

Visual-check differences marked "needs Alex" count as S1.

## How to report at a stop

One short message to Alex, plus the same as an issue comment when it's about an
issue:

```md
**Autopilot stopped: S<n> <name>**
Issue: #<id> <title> (branch `<branch>`)
Done so far: <bullets>
Need from you: <the exact question or action, answerable in one reply>
Resume: say "continue" (or answer the question) and I'll pick up from <step>.
```

When Alex answers: record the answer in the devlog (and in the design docs if it's a
design decision; that's a docs change through the normal review gate), remove
`needs-alex`, and continue the loop.

## Never

- Merge, push to `main`, force-push, or run `record-review.sh` yourself.
- Start a second issue while one has unpushed work.
- Change the design docs' rules or tokens on your own to make something fit.
- Keep going past a stop point because the fix "seems obvious".
