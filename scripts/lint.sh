#!/usr/bin/env bash
# Lint Satsuma's QML with the Qt 6 qmllint (design doc §2.5).
#
# /usr/bin/qmllint on this machine is Qt 5's: on Satsuma's files it prints nothing
# and exits 255, so a "pass" from it proves nothing (#1 devlog, #34).
#
# Usage: scripts/lint.sh [file.qml ...]   (paths relative to shell/ or the repo; default: all)
# Arguments are always files: options are not passed on to qmllint.
# Exit 0 when the only warnings are the known exceptions (DoD §2.5):
#   - "Type <Name> not declared as singleton in qmldir but using pragma Singleton"
# Anything else, or a missing setup, exits 1.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
qmllint=/usr/lib/qt6/bin/qmllint
ini="$repo/shell/.qmlls.ini"

if [[ ! -x "$qmllint" ]]; then
    echo "lint: $qmllint not found (package qt6-declarative)" >&2
    exit 1
fi

# Quickshell writes its import dir (qs.* modules) into shell/.qmlls.ini when the
# shell starts, if that file exists. Fresh clone: create it and run the shell once.
build=""
[[ -f "$ini" ]] && build="$(sed -n 's/^buildDir="\(.*\)"/\1/p' "$ini")"
if [[ -z "$build" || ! -d "$build" ]]; then
    echo "lint: no Quickshell import dir yet. Run once, then retry:" >&2
    echo "  touch shell/.qmlls.ini && env -u QT_SCALE_FACTOR timeout 3 qs -p shell/" >&2
    exit 1
fi

cd "$repo/shell"
if [[ $# -eq 0 ]]; then
    mapfile -t files < <(find . -name '*.qml' -not -path './.*' | sort)
else
    files=("${@#shell/}")
fi

out="$("$qmllint" -I "$build" -- "${files[@]}" 2>&1)" || true
printf '%s\n' "$out" | grep -v '^\s*$' || true

# Count warnings that aren't the known singleton exception.
other="$(printf '%s\n' "$out" | grep -E '^(Warning|Error):' \
    | grep -vc 'not declared as singleton in qmldir but using pragma Singleton' || true)"
if [[ "$other" -gt 0 ]]; then
    echo "lint: $other warning(s) besides the known exceptions" >&2
    exit 1
fi
echo "lint: ok (${#files[@]} files)"
