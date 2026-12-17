#!/usr/bin/env bash
# Run the Satsuma shell so one design px = one physical px (design doc §1.5, #20).
#
# Tokens are px at 1920×1080 measured from the mockups. Hyprland scales Wayland
# surfaces by the monitor's scale, so the shell sets QT_SCALE_FACTOR = 1 / that scale
# to cancel it: on a 1920×1080 panel at scale 1.6 the shell looks exactly like the
# mockups. Uses the focused monitor's scale; monitors with different scales are not
# handled yet (#20 devlog).
#
# Usage: scripts/run-shell.sh [extra qs arguments]   (from anywhere)
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
scale="$(hyprctl monitors -j | jq -r '[.[] | select(.focused)][0].scale // 1')"
factor="$(awk -v s="$scale" 'BEGIN { printf "%.4f", 1 / s }')"

exec env QT_SCALE_FACTOR="$factor" qs -p "$repo/shell" "$@"
