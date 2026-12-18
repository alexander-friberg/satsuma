#!/usr/bin/env bash
# Satsuma's accent from the wallpaper (#121). waypaper runs this after every change:
#   post_command = /home/alex/projects/satsuma/scripts/set-wallpaper.sh $wallpaper
#
# Writes ${XDG_CACHE_HOME:-~/.cache}/satsuma/theme.json, which the shell watches
# (Config → Theme.accent, and the lock screen's wallpaper):
#   { "accent": "#rrggbb", "wallpaper": "/path/to/image" }
#
# accent = tone 60 of matugen's primary palette: the wallpaper's hue at the lightness
# of the designed accent #6d9863 (L* ≈ 59), so white on it keeps its contrast
# (tokens.md → accent). Images without a usable colour fall back to #6d9863's hue.
# If matugen can't read the file (a video, say), the previous theme stays.
#
# Usage:
#   scripts/set-wallpaper.sh <image>             accent from the image
#   scripts/set-wallpaper.sh --accent '#rrggbb'  your own accent, exactly; keeps the
#                                                wallpaper
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
out="${XDG_CACHE_HOME:-$HOME/.cache}/satsuma/theme.json"
fallback="#6d9863"
for tool in matugen jq; do
    if ! command -v "$tool" > /dev/null; then
        echo "set-wallpaper: $tool is not installed (docs/dependencies.md)" >&2
        exit 1
    fi
done
mkdir -p "$(dirname "$out")"

# Temporary files, removed on any exit.
tmp="$(mktemp -d)"
staged=""
trap 'rm -rf "$tmp"; [[ -n "$staged" ]] && rm -f "$staged"; true' EXIT

# Tell a running shell to re-read the file (best effort: no shell, nothing to do).
reload_shell() {
    env -u QT_SCALE_FACTOR qs -p "$repo/shell" ipc call satsuma reloadTheme \
        > /dev/null 2>&1 || true
}

if [[ "${1:-}" == "--accent" ]]; then
    accent="${2:-}"
    if [[ ! "$accent" =~ ^#[0-9a-fA-F]{6}$ ]]; then
        echo "set-wallpaper: --accent needs #rrggbb, got '$accent'" >&2
        exit 1
    fi
    wallpaper=""
    if [[ -f "$out" ]]; then
        wallpaper="$(jq -r '.wallpaper // ""' "$out" 2>/dev/null || true)"
    fi
    staged="$(mktemp "$out.XXXXXX")"
    jq -n --arg a "$accent" --arg w "$wallpaper" '{accent: $a, wallpaper: $w}' > "$staged"
    mv "$staged" "$out"
    staged=""
    reload_shell
    exit 0
fi

image="${1:?usage: set-wallpaper.sh <image> | --accent '#rrggbb'}"

# matugen renders into a temporary file; the shell only sees a complete one (mv).
cat > "$tmp/config.toml" <<TOML
[config]

[templates.satsuma]
input_path = "$repo/matugen/theme.json.tmpl"
output_path = "$tmp/theme.json"
TOML

if ! matugen -c "$tmp/config.toml" image "$image" --mode dark --prefer saturation \
        --fallback-color "$fallback" --quiet 2> /dev/null; then
    echo "set-wallpaper: matugen couldn't read '$image'; theme unchanged" >&2
    exit 0
fi
if ! jq -e '.accent | test("^#[0-9a-fA-F]{6}$")' "$tmp/theme.json" > /dev/null 2>&1; then
    echo "set-wallpaper: no usable accent for '$image'; theme unchanged" >&2
    exit 0
fi
# Next to the target first, so the rename is atomic on the same filesystem.
staged="$(mktemp "$out.XXXXXX")"
cp "$tmp/theme.json" "$staged"
mv "$staged" "$out"
staged=""
reload_shell
