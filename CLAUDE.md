# CLAUDE.md

This repo is a Hyprland desktop shell (QML via Quickshell) plus a Hyprland Lua config.
The design document is the source of truth. Read it before doing anything.

## Read first

1. `satsuma-design.md`: principles, behavior, architecture rules, the agent SOP (§2.2),
   decorum (§2.3), git conventions (§2.4), Definition of done (§2.5), **open
   questions (§6)**.
2. `docs/design/tokens.md`: every color, size, font and timing.
3. The `docs/design/<mockup>.md` files relevant to your issue.

## Skills (`.claude/skills/`)

Use them; they are how the SOP is carried out here.

| When | Skill |
|---|---|
| Starting an issue | `start-issue` |
| Anything in `shell/` | `quickshell-qml` |
| Anything in `hypr/` | `hyprland-lua` |
| Anything visible changed | `visual-check` |
| Work done, opening the PR | `open-pr` |
| Alex says "/autopilot" / "run autopilot" | `autopilot` |

## Non-negotiables

- Follow the SOP in `satsuma-design.md` §2.2 step by step: plan in
  `docs/issues/<id>-<slug>/plan.md`, branch `<type>/<id>-<slug>`, devlog anything
  unusual, run the `reviewer` subagent before every commit, merge only with Alex's
  approval.
- **Review gate:** `git commit` is blocked by a hook until the `reviewer` subagent
  has recorded PASS for exactly the staged changes. Stage → run the reviewer → fix
  findings → stage → review again → commit. Never run
  `.claude/scripts/record-review.sh` yourself and never touch `.claude/review/`:
  only the reviewer records verdicts. If the gate blocks you, follow its message,
  don't work around it.
- **Git control:** you may branch, commit, push feature branches and open PRs on your
  own. Merging (`gh pr merge`, `git merge`) always waits for Alex: present the PR,
  ask, and only run the merge after a yes. Never push to `main` or force-push.
- No hardcoded values in QML. Everything goes through `Theme` (singleton in
  `shell/theme/Theme.qml`, mirrors `tokens.md`).
- No linear easing, no animation over 350 ms.
- Anything unclear, or listed in §6 Open questions: **ask Alex**, don't guess.
- New package → `docs/dependencies.md` + a line in the issue devlog explaining why.
- Hyprland uses the Lua config (0.55+). Check the wiki for the installed version
  before writing config.
- Use `nvim` (never `nano`) in any commands or instructions you write for Alex.
