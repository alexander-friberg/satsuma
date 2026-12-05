# Dependencies

Master list of everything Satsuma needs. Agents add a row here whenever they install
something (design doc §2.3) and explain *why* in that issue's devlog.

Status: **planned** (expected, not yet installed by an issue) · **in use** · **removed**.

## Core

| Package | Purpose | Required | Version | Status | Added in |
|---|---|---|---|---|---|
| hyprland | Compositor, Lua config | yes | ≥ 0.55 (record tested version) | in use | – |
| quickshell | Runs the QML shell | yes | pin when set up | planned | – |
| hyprpaper | Wallpaper (kept) | yes | | in use | – |
| JetBrains Mono Nerd Font | Only UI font | yes | | in use | – |
| Lucide icons | Icon set, SVGs bundled in `shell/assets/icons/` | yes (vendored) | record release | planned | – |
| qmllint (Qt 6 declarative tools) | Definition of done linting | dev | | planned | – |
| git | Version control | dev | | in use | – |
| gh (GitHub CLI) | Issues, PRs, merges from the agent workflow | dev | | planned | – |
| jq | Review gate hook reads its JSON input | dev | | planned | – |
| grim | Screenshots for the `visual-check` skill | dev | | planned | – |

## Expected for modules (confirm during implementation)

| Package | Likely needed for | Status |
|---|---|---|
| upower | Battery | planned |
| pipewire / wireplumber | Volume | planned |
| brightnessctl | Brightness | planned |
| NetworkManager | Wi-Fi state/toggle | planned |
| bluez | Bluetooth state/toggle | planned |
| power-profiles-daemon | Power profile tiles in the Battery card | planned |
| night-mode backend (e.g. hyprsunset) | Night mode toggle + warmth slider; choose in its issue | planned |

## Replaced (to uninstall once the shell takes over)

| Package | Replaced by | Status |
|---|---|---|
| waybar | Bar | in use until replaced |
| mako | Notification center | in use until replaced |
| wofi | App launcher card | in use until replaced |
