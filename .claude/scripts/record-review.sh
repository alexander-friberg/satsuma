#!/usr/bin/env bash
# Records the reviewer subagent's verdict for the currently staged changes.
#
# ONLY the reviewer subagent runs this, as the last step of a review:
#   .claude/scripts/record-review.sh PASS
#   .claude/scripts/record-review.sh FAIL
#
# The commit gate (.claude/hooks/require-review.sh) lets `git commit` through
# only when the verdict is PASS and the staged diff still matches.

set -euo pipefail

verdict="${1:-}"
if [[ "$verdict" != "PASS" && "$verdict" != "FAIL" ]]; then
  echo "usage: record-review.sh PASS|FAIL" >&2
  exit 1
fi

root=$(git rev-parse --show-toplevel)
cd "$root"

if git diff --cached --quiet; then
  echo "record-review: nothing is staged, so there is nothing to record a verdict for." >&2
  exit 1
fi

mkdir -p .claude/review
hash=$(git diff --cached --binary --no-color | sha256sum | cut -d' ' -f1)
branch=$(git branch --show-current)

printf '%s %s\n' "$verdict" "$hash" >.claude/review/verdict
printf '%s  %-4s  %s  %s\n' "$(date -Iseconds)" "$verdict" "$branch" "$hash" >>.claude/review/log

echo "Recorded $verdict for the staged changes on $branch ($hash)."
