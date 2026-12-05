#!/usr/bin/env bash
# Creates the Satsuma backlog as GitHub issues from docs/backlog/*.md.
#
# Usage (from the repo root, after `gh auth login`):
#   scripts/create-issues.sh --dry-run   # show what would be created
#   scripts/create-issues.sh             # create the issues
#
# Each backlog file has front matter:
#   title:   issue title
#   labels:  comma-separated labels (ready / needs-alex / ...)
#   depends: comma-separated keys of earlier backlog files (file name without
#            the NN- prefix and .md), turned into "depends on #N" lines
#
# Files are processed in name order, so dependencies always exist before the
# issues that need them. Safe to re-run: an issue whose exact title already
# exists (open or closed) is skipped and its number reused for dependencies.

set -euo pipefail

dry_run=false
[[ "${1:-}" == "--dry-run" ]] && dry_run=true

cd "$(git rev-parse --show-toplevel)"
backlog_dir="docs/backlog"

for tool in gh jq; do
  command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 1; }
done

# Workflow labels (same as docs/setup.md step 5). --force updates if they exist.
ensure_labels() {
  gh label create ready       --color 6d9863 --description "Agents may pick this up" --force >/dev/null
  gh label create in-progress --color d9d9d9 --description "Claimed by an agent"     --force >/dev/null
  gh label create needs-alex  --color 986363 --description "Waiting for Alex"        --force >/dev/null
  gh label create blocked     --color 575757 --description "Waiting on something else" --force >/dev/null
}

field() { sed -n "s/^$2: *//p" "$1" | head -n1; }
split_csv() { tr ',' '\n' <<<"$1" | sed 's/^ *//; s/ *$//' | sed '/^$/d'; }

if $dry_run; then
  existing='[]'
else
  ensure_labels
  existing=$(gh issue list --state all --limit 1000 --json number,title)
fi

declare -A number_of
created=0 skipped=0

for file in "$backlog_dir"/[0-9][0-9]-*.md; do
  key=$(basename "$file" .md); key=${key#[0-9][0-9]-}
  title=$(field "$file" title)
  labels=$(field "$file" labels)
  depends=$(field "$file" depends)

  # Dependencies → "depends on #N"
  dep_lines=""
  while read -r dep; do
    [[ -z "$dep" ]] && continue
    if [[ -z "${number_of[$dep]:-}" ]]; then
      echo "error: $file depends on '$dep', which has no issue yet (check the key and file order)" >&2
      exit 1
    fi
    dep_lines+="- depends on #${number_of[$dep]}"$'\n'
  done < <(split_csv "$depends")

  # Already on GitHub?
  existing_number=$(jq -r --arg t "$title" '.[] | select(.title == $t) | .number' <<<"$existing" | head -n1)
  if [[ -n "$existing_number" ]]; then
    number_of[$key]=$existing_number
    echo "skip   #$existing_number  $title (exists)"
    skipped=$((skipped + 1))
    continue
  fi

  body_file=$(mktemp)
  awk 'n >= 2 { print } /^---$/ { n++ }' "$file" >"$body_file"
  if [[ -n "$dep_lines" ]]; then
    printf '\n## Dependencies\n\n%s' "$dep_lines" >>"$body_file"
  fi

  label_args=()
  while read -r l; do [[ -n "$l" ]] && label_args+=(--label "$l"); done < <(split_csv "$labels")

  if $dry_run; then
    number_of[$key]="?$key"
    echo "create  [$labels]  $title"
    [[ -n "$dep_lines" ]] && sed 's/^/          /' <<<"${dep_lines%$'\n'}"
  else
    url=$(gh issue create --title "$title" --body-file "$body_file" "${label_args[@]}")
    number_of[$key]=${url##*/}
    echo "create #${number_of[$key]}  [$labels]  $title"
  fi
  rm -f "$body_file"
  created=$((created + 1))
done

echo
if $dry_run; then
  echo "Dry run: $created issue(s) would be created. Run without --dry-run to create them."
else
  echo "Done: $created created, $skipped skipped."
fi
