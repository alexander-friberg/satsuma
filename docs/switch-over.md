# Switching the desktop over to Satsuma

For Alex (#32). These steps change only your own config in `~/.config/hypr/`; the
repo side is already in place. Each step can be undone the same way.

## What changes

- **Satsuma takes over:** the bar, notifications, the launcher, the quick-settings
  cards, the power card and the lock screen.
- **Hyprpaper draws the wallpaper:** your `hyprpaper.conf` already points at
  `~/wps/kaiju.png`.
- **These keys move to Satsuma** (`hypr/satsuma.lua`):

  | Key | Action |
  |---|---|
  | SUPER+Space | Launcher |
  | SUPER+Tab | Overlay |
  | SUPER+T | Terminal (`kitty herdr`) |
  | SUPER+Escape | Power card |
  | SUPER+B | Bluetooth card |
  | SUPER+I | Wi-Fi card |
  | Volume and brightness keys | `wpctl` and `brightnessctl` |

- **Gone:** the wallpaper picker (SUPER+Z), calendar (SUPER+A), Noctalia settings
  (SUPER+,), bar toggle (SUPER+Shift+B), the Alt+Tab switcher and the Noctalia
  plugins (#32 Q1).

## Steps

0. **Install hyprpaper** (not on the system yet; Noctalia drew the wallpaper):
   `sudo pacman -Syu hyprpaper` (a full upgrade: a plain `-S` fails when the system is
   behind the repo). Your `~/.config/hypr/hyprpaper.conf` is already set up.
1. **Autostart.** Run `nvim ~/.config/hypr/autostart.lua` and replace the line
   ```lua
   hl.exec_cmd("noctalia")
   ```
   with
   ```lua
   hl.exec_cmd("hyprpaper")
   hl.exec_cmd("/home/alex/projects/satsuma/scripts/run-shell.sh")
   ```
2. **Keys.** Run `nvim ~/.config/hypr/hyprland.lua` and delete the line
   `require("binds.noctalia")`. Satsuma's keys switch on by themselves once that file
   is no longer loaded. You don't need to edit `binds/system.lua`: Satsuma's binds
   replace its media keys.
3. *(Optional)* In the same file, delete `require("noctalia").apply_theme()`. It's
   harmless, because `satsuma.lua` loads later and sets the border colours, but it no
   longer does anything useful.
4. **Switch now, without logging out:**
   ```sh
   pkill -x noctalia; hyprctl reload
   hyprpaper & disown
   ~/projects/satsuma/scripts/run-shell.sh & disown
   ```
   Or simply log out and back in. If SUPER+Space does nothing after the reload,
   Hyprland kept the old Lua state, in which Noctalia's binds still count as loaded:
   log out and back in once, and Satsuma's keys switch on.
5. **Check:**
   - The wallpaper is there.
   - The Satsuma bar shows, and the layout leaves room for it.
   - SUPER+Space opens the launcher.
   - SUPER+Tab opens the overlay.
   - The volume keys change the volume card's slider.
   - A notification (`notify-send hi`) arrives in the mail badge.
   - Lock once from the power card, with a TTY to fall back on (recovery:
     `docs/design/lock-screen.md`).
6. Tell the agent "switched": it merges the PR.

## Going back

Undo steps 1 and 2 (`noctalia` back in `autostart.lua`, `require("binds.noctalia")`
back in `hyprland.lua`), then run:

```sh
qs kill -p ~/projects/satsuma/shell; pkill -x hyprpaper; hyprctl reload; noctalia & disown
```

Noctalia's binds load again, so Satsuma's keys switch off by themselves.
