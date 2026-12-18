# Dependencies

Master list of everything Satsuma needs. Agents add a row here whenever they install
something (design doc §2.3) and explain *why* in that issue's devlog.

Status: **planned** (expected, not yet installed by an issue) · **in use** · **removed**.

## Core

| Package | Purpose | Required | Version | Status | Added in |
|---|---|---|---|---|---|
| hyprland | Compositor, Lua config | yes | 0.57.2 (tested) | in use | #1 |
| quickshell | Runs the QML shell | yes | 0.3.2 (Arch `0.3.2-1`; built against Qt 6.12.0, see #1 devlog) | in use | #1 |
| hyprpaper | Wallpaper (kept) | yes | | in use | – |
| JetBrains Mono Nerd Font | Only UI font | yes | | in use | – |
| Lucide icons | Icon set, SVGs bundled in `shell/assets/icons/` (ISC, `LICENSE` alongside) | yes (vendored) | 1.87.0 ([release](https://github.com/lucide-icons/lucide/releases/tag/1.87.0)) | in use | #1 |
| qmllint (Qt 6 declarative tools) | Definition of done linting; run through `scripts/lint.sh`, which uses `/usr/lib/qt6/bin/qmllint` (`/usr/bin/qmllint` is Qt 5's) | dev | qt6-declarative 6.12.1 | in use | #1 |
| git | Version control | dev | | in use | – |
| gh (GitHub CLI) | Issues, PRs, merges from the agent workflow | dev | | in use | #1 |
| jq | Review gate hook reads its JSON input | dev | | in use | #1 |
| grim | Screenshots for the `visual-check` skill | dev | | in use | #1 |

## Expected for modules (confirm during implementation)

| Package | Likely needed for | Status |
|---|---|---|
| upower | Battery (`services/Battery.qml`, #11) | in use |
| pipewire / wireplumber | Volume (`services/Audio.qml`, #12) | in use |
| brightnessctl | Brightness (`services/Brightness.qml`, #13; live updates via `udevadm monitor`) | in use |
| NetworkManager | Wi-Fi state/toggle (`services/Wifi.qml` via Quickshell.Networking, #14) | in use |
| bluez | Bluetooth state/toggle (`services/BluetoothState.qml` via Quickshell.Bluetooth, #15) | in use |
| power-profiles-daemon | Power profile tiles in the Battery card (`services/Battery.qml`, #11; 0.30) | in use |
| wireplumber (`wpctl`) | Volume / mute keys (`hypr/satsuma.lua`, #32) | in use |
| brightnessctl | Brightness keys (`hypr/satsuma.lua`, #32) | in use |
| hyprpaper | Draws the wallpaper (design doc §3.7, #32 Q3) | in use (installed by Alex with `sudo pacman -Syu hyprpaper`; a plain `-S` fails as a partial upgrade) |
| hyprsunset | Night mode toggle + warmth slider (chosen in #13; v0.4.0, `hyprctl hyprsunset`) | in use |
| herdr | SUPER+T opens `kitty herdr` (`hypr/satsuma.lua`, #109); Alex's own install in `~/.local/bin`, not a system package | in use |
| matugen | Theme-sync's colour engine: `scripts/satsuma-theme` renders `theme/templates/` with it (#121, #125; pinned 4.2.0, extra) | in use (installed by Alex) |
| python | Runs `scripts/satsuma-theme`, standard library only (#125; 3.14, extra) | in use |
| adw-gtk-theme | GTK 3 theme that uses the palette's named colours; `Adwaita-dark` ignores them (#129; 6.5-1) | in use (installed by Alex) |
| qt6ct | Gives Qt 6 apps the generated colour scheme (#129; 0.11-10) | in use (installed by Alex) |
| spicetify | Spotify's colours: `scripts/satsuma-theme` runs `spicetify refresh -n` (#131; 2.46.3, in `~/.spicetify`). After a Spotify update Alex runs `spicetify backup apply -n`; `satsuma-theme status` says when | in use (installed by Alex) |
| waypaper | Wallpaper picker (replaces Noctalia's); its `post_command` runs `scripts/satsuma-theme apply` (#121, #125; 2.9, AUR) | in use (installed by Alex) |

## Replaced (to uninstall once the shell takes over)

| Package | Replaced by | Status |
|---|---|---|
| noctalia | Bar, notification center, launcher, cards, lock screen (Alex ran Noctalia, not Waybar / Mako / Wofi; #32 Q1) | replaced once Alex follows `docs/switch-over.md`; uninstall after a few days without missing it |
