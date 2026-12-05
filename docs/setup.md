# One-time setup

What to do once, by hand, before agents start working in this repo. Agents can't do
these steps for you. Most of them are exactly what keeps agents in check.

## 1. Tools

Install `git`, `gh` (GitHub CLI), `jq` and `grim`, then sign in to GitHub:

```sh
gh auth login
```

`jq` is needed by the review gate hook. Without it the hook fails and blocks every
`git commit`.

## 2. Make the scripts executable

```sh
chmod +x .claude/hooks/require-review.sh .claude/scripts/record-review.sh
```

Git keeps the executable bit, so commit after this and it stays set for every clone.

## 3. Trust the folder in Claude Code

Start Claude Code in the repo root and accept the workspace trust prompt. Until you
do, the `allow` rules in `.claude/settings.json` don't apply (you'll be asked about
every git command), while `ask` and `deny` rules apply from the start.

Check with `/status`: the `Setting sources` line should list *Shared project
settings*. Run `/hooks` to see the review gate registered under `PreToolUse`.

Always start Claude Code from the **repo root**. The project settings file is read
from the folder the session starts in.

## 4. Create the repo and protect `main`

This is the hard guarantee: even if something slips past the permission rules,
GitHub refuses it.

**Plan note:** on a free personal account, rulesets only work on **public** repos. A
private repo needs GitHub Pro (or Team/Enterprise).

### From the terminal (gh)

Run from the repo root (switch `--public` to `--private` only if you have Pro):

```sh
git init -b main
git add -A
git commit -m "chore: initial design docs and agent setup"
gh repo create satsuma --public --source=. --remote=origin --push \
  --description "Satsuma, a Hyprland desktop shell in QML"

gh api --method POST "repos/{owner}/{repo}/rulesets" --input - <<'JSON'
{
  "name": "protect-main",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false
      }
    }
  ]
}
JSON

gh api "repos/{owner}/{repo}/rulesets"
```

`gh api` fills in `{owner}` and `{repo}` from the repo you're standing in. The last
command lists the rulesets so you can see `protect-main` is there.

### Or by hand on github.com

1. **Settings → Rules → Rulesets → New ruleset → New branch ruleset**
2. Name: `protect-main`, Enforcement status: **Active**
3. Target branches: **Add target → Include default branch**
4. Branch rules, tick:
   - **Restrict deletions**
   - **Block force pushes**
   - **Require a pull request before merging**, with **Required approvals: 0**
5. Save.

Why 0 approvals: the agent pushes and opens PRs with *your* GitHub account, and
GitHub never lets an author approve their own PR. With 1 or more, you could never
merge. The approval step lives in Claude Code instead (the `ask` rule on
`gh pr merge`) and in you pressing merge.

(GitHub moves menu items around now and then. If the path differs, look for
"Rulesets" or "Branch protection rules" under the repo's settings.)

## 5. Issue labels

The workflow (and autopilot) is driven by four labels. Create them once:

```sh
gh label create ready       --color 6d9863 --description "Agents may pick this up"
gh label create in-progress --color d9d9d9 --description "Claimed by an agent"
gh label create needs-alex  --color 986363 --description "Waiting for Alex"
gh label create blocked     --color 575757 --description "Waiting on something else"
```

Label an issue `ready` only when it's fully specified. Write dependencies in the body
as `depends on #N`.

### Create the backlog

The whole not-yet-implemented plan is in `docs/backlog/`, one file per issue. This
creates them all (and the labels above) in dependency order:

```sh
scripts/create-issues.sh --dry-run   # check first
scripts/create-issues.sh
```

Re-running is safe: issues whose title already exists are skipped. Issues waiting on
your open questions are created with `needs-alex`; answer them and relabel `ready`.

## 6. Test workspace

`visual-check` takes full-screen screenshots only on **workspace 9**, so your own
windows never end up in them. Keep workspace 9 free while agents work, or change the
number in `.claude/skills/visual-check/SKILL.md`.

## 7. Check it works

In a Claude Code session on a test branch:

- Ask it to commit something without a review → it should be blocked with
  "Satsuma review gate: no review recorded".
- Ask it to merge a PR → you should get a permission prompt.
- `git push origin main` from your own terminal → GitHub should reject it.

## 8. Start autopilot

With at least one issue labelled `ready`, start Claude Code in the repo root and
type `/autopilot` (or "run autopilot"). It works until it hits a stop point
(design doc §2.7), then tells you what it needs. Answer, or say "continue".
