#!/usr/bin/env bash
# PreToolUse hook for the Bash tool (registered in .claude/settings.json).
#
# Blocks `git commit` unless the reviewer subagent has recorded a PASS for
# exactly the changes that are staged right now. Any other command passes
# through untouched (exit 0 = no decision, normal permission rules apply).
#
# How it works:
#   1. The reviewer runs .claude/scripts/record-review.sh PASS|FAIL, which
#      writes "<verdict> <sha256 of the staged diff>" to .claude/review/verdict.
#   2. On `git commit`, this hook hashes the staged diff again and compares.
#      Changed anything after the review? The hashes differ and the commit is
#      blocked until the reviewer runs again.
#
# Exit 2 blocks the tool call; the message on stderr is shown to Claude.

set -euo pipefail

block() {
  echo "Satsuma review gate: $1" >&2
  exit 2
}

input=$(cat)
command=$(jq -r '.tool_input.command // empty' <<<"$input")

# Only `git commit` (also `git -C <dir> commit`, and after ; && || or a pipe).
if ! grep -Eq '(^|[;&|(])[[:space:]]*git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+commit\b' <<<"$command"; then
  exit 0
fi

# Staging inside the same command would change the diff after the hash check.
if grep -Eq '\bgit([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+(add|rm|mv)\b' <<<"$command"; then
  block "stage files in a separate command, then run the reviewer, then commit."
fi

# -a / --all would commit unstaged (unreviewed) changes.
if grep -Eq '[[:space:]](--all|-a|-[a-zA-Z]*a[a-zA-Z]*)([[:space:]]|$)' <<<"$command"; then
  block "don't use -a/--all. Stage with git add, run the reviewer, then commit."
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# Nothing staged: let git itself report that.
if git diff --cached --quiet; then
  exit 0
fi

staged_hash=$(git diff --cached --binary --no-color | sha256sum | cut -d' ' -f1)
verdict_file=".claude/review/verdict"

if [[ ! -f "$verdict_file" ]]; then
  block "no review recorded. Run the reviewer subagent on the staged changes first."
fi

read -r verdict reviewed_hash <"$verdict_file" || true

if [[ "${reviewed_hash:-}" != "$staged_hash" ]]; then
  block "the staged changes are not what the reviewer last checked. Run the reviewer subagent again."
fi

if [[ "${verdict:-}" != "PASS" ]]; then
  block "the last review was CHANGES REQUIRED. Fix the findings (or note deferred ones in the devlog), stage, and run the reviewer again."
fi

exit 0
