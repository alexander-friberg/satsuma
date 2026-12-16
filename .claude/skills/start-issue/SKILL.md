---
name: start-issue
description: Begin work on a Satsuma GitHub issue - read it, gather the relevant design docs, write plan.md from the template, create the branch and flag open questions. Use at the start of every issue (SOP steps 1-3).
---

# Start an issue

Input: an issue number. If none was given, pick one as described in the `autopilot`
skill (step 3), or ask Alex.

## 1. Sync and read

```sh
git switch main && git pull --ff-only
gh issue view <id> --comments
```

Make sure the issue isn't already in progress (label `in-progress`, an open PR, or an
existing `feat/<id>-*` branch). If it is, stop and ask.

## 2. Gather what applies

- `satsuma-design.md`: the sections the issue touches. Always §1 (principles) and
  §4.3 (architecture rules).
- `docs/design/tokens.md`: list every token you'll need. **A missing token is a
  question for Alex, not something to invent.**
- `docs/design/*.md` for the mockups involved.
- `satsuma-design.md` §6 Open questions: does the issue depend on any? If yes, it's a
  stop point: ask before planning around a guess.
- Related closed issues/PRs for patterns already established (`gh pr list --state
  merged --search <keyword>`).

## 3. Write the plan

Slug: 2–4 words of the issue title, kebab-case. Copy
`docs/issues/_template/plan.md` and `devlog.md` to `docs/issues/<id>-<slug>/` and fill
in `plan.md`:

- Goal, references, **tokens used**, **mockups to compare** (for `visual-check`)
- Approach as ordered steps naming the files to create or change
- New dependencies (if any: these need Alex if they require installing system
  packages)
- Edge cases from DoD §2.5 that apply, plus issue-specific ones
- Open questions

## 4. Branch and claim

```sh
git switch -c feat/<id>-<slug>        # or fix/ docs/ chore/
gh issue edit <id> --add-label in-progress --remove-label ready
```

Commit the plan as the first commit of the branch (stage → reviewer → commit, as
always; the reviewer checks the plan against the docs).

## 5. Questions?

If the plan has open questions: comment them on the issue
(`gh issue comment <id> --body ...`), add the `needs-alex` label, and stop until Alex
answers. The comment starts with `**Questions for Alex**` and numbers the questions
(Q1, Q2…), each with a proposal Alex can accept with "ok". Questions and replies
both post from Alex's account, so the `question-checker` agent finds the
questions by that header. Otherwise continue with implementation, using `quickshell-qml` and/or
`hyprland-lua`.
