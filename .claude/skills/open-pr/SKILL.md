---
name: open-pr
description: Open a Satsuma pull request into main with the standard body, Definition-of-done evidence and links, then ask Alex for merge approval. Use when an issue's work is reviewed, committed and pushed (SOP steps 7-8).
---

# Open a PR and ask for merge

## 1. Preconditions

- Every commit on the branch went through the review gate (it can't be otherwise).
- `git status` is clean and the branch is pushed: `git push -u origin <branch>`.
- `plan.md` describes what was actually built; the devlog has the visual check (if
  UI changed) and anything unusual.
- `scripts/lint.sh <changed .qml files>` exits 0 (Qt 6 qmllint; see `quickshell-qml` §6).

If any of these fails, fix it first. Don't open a PR "to fix later".

## 2. Create it

Title: Conventional Commits style, e.g. `feat(bar): workspace dots (#12)`.

```sh
gh pr create --base main --head <branch> --title "<title>" --body-file <tmpfile>
```

Body template:

```md
Closes #<id>

## What
<2–5 lines: what changed, in Alex's terms (what you'll see on screen)>

## Docs
- Plan: docs/issues/<id>-<slug>/plan.md
- Devlog: docs/issues/<id>-<slug>/devlog.md
- Screenshots: docs/issues/<id>-<slug>/screenshots/ (vs docs/design/<mockup>.png)

## Definition of done
- [x] Matches issue, design doc and mockup .md: <evidence>
- [x] No hardcoded values; all through Theme
- [x] Animations per §1.3, reducedMotion works
- [x] qmllint clean: <files>
- [x] Edge cases tested: <list with result each>
- [x] Reviewer PASS on every commit
- [x] plan / devlog / dependencies up to date
- [ ] Alex approved

## Needs your attention
<deviations, deferred reviewer notes, new dependencies; "nothing" if none>
```

Only tick a box you actually verified; leave it unticked with a note otherwise.

## 3. Ask for the merge

Tell Alex, briefly: the PR link, what changed, anything under "Needs your
attention", and ask: **"Merge into main?"** Add the `needs-alex` label to the issue.

Then **wait**. On an explicit yes:

```sh
gh pr merge <number> --squash --delete-branch
```

(Claude Code will also prompt Alex for this command; that's the second confirmation,
by design.) Then remove `needs-alex`/`in-progress` from the issue if it's still open,
and `git switch main && git pull --ff-only`.

On "no" or change requests: note them in the devlog, fix on the same branch (review
gate as usual), push, and ask again.
