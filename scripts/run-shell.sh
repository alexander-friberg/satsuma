#!/usr/bin/env bash
# Run the Satsuma shell at the monitor's scale (design doc §1.5, #113).
#
# Tokens are px at 1920×1080 measured from the mockups; one design px is one logical
# px, so Hyprland scales the shell like every other app (Alex, #113; it cancelled the
# scale with QT_SCALE_FACTOR = 1 / scale from #20 to #113). The session's own
# QT_SCALE_FACTOR (for other Qt apps, #3) is removed so it never stacks on top.
#
# Usage: scripts/run-shell.sh [extra qs arguments]   (from anywhere)
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
exec env -u QT_SCALE_FACTOR qs -p "$repo/shell" "$@"
