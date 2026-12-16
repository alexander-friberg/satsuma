#!/usr/bin/env bash
# List open questions to Alex and any replies to them (#55). Read-only: runs only
# `gh issue list`, `gh issue view` and `gh pr list`.
#
# Usage: scripts/open-questions.sh
# For each open `needs-alex` issue, one of:
#   MERGE PENDING  an open PR's branch has /<n>- or its title has (#<n>)
#   NOT ASKED      no question comment (labelled for questions in the body or §6)
#   WAITING        question comment, no reply after it
#   REPLIED        question comment plus every later comment, printed in full,
#                  for the question-checker agent to read
# A question comment starts with "**Questions for Alex", "Questions for Alex" or
# "**Autopilot stopped". Questions and replies both post from Alex's account, so
# the header is the only marker; a reply quoting a question starts with ">".
set -euo pipefail

prs="$(gh pr list --state open --json number,title,headRefName)"

gh issue list --state open --label needs-alex --limit 100 --json number,title \
    --jq '.[] | "\(.number)\t\(.title)"' |
while IFS=$'\t' read -r n title; do
    pr="$(jq -r --arg n "$n" '[.[] | select((.headRefName | test("/" + $n + "-"))
        or (.title | contains("(#" + $n + ")")))][0].number // empty' <<<"$prs")"
    if [[ -n "$pr" ]]; then
        echo "#$n $title: MERGE PENDING (PR #$pr)"
        continue
    fi

    comments="$(gh issue view "$n" --json comments --jq '.comments')"
    last="$(jq -r '[to_entries[] | select(.value.body
        | test("\\A(\\*\\*)?(Questions for Alex|Autopilot stopped)"))] | last | .key // empty' \
        <<<"$comments")"
    if [[ -z "$last" ]]; then
        echo "#$n $title: NOT ASKED (needs-alex, no question comment)"
    elif [[ "$(jq --argjson k "$last" 'length - $k - 1' <<<"$comments")" -eq 0 ]]; then
        echo "#$n $title: WAITING (no reply since question comment)"
    else
        echo "#$n $title: REPLIED"
        jq -r --argjson k "$last" '.[$k:] | to_entries[]
            | (if .key == 0 then "--- question comment" else "--- reply \(.key)" end)
              + " (\(.value.createdAt))\n\(.value.body)"' <<<"$comments"
        echo "--- end #$n"
    fi
done
