# #32 — chore: switch the desktop over to Satsuma

Issue: https://github.com/alexander-friberg/satsuma/issues/32
Branch: `chore/32-switch-over`

## Goal

Make Satsuma the shell Alex runs: written steps Alex applies to their own config
(stop point S5), the repo side ready for them, and the §6 Q6 font pass.

## References

- Alex on #32 (recorded on the issue): Q1 ok (Satsuma replaces **Noctalia**, not
  Waybar / Mako / Wofi; Noctalia's extras are dropped), Q2 ok (shell keys + media keys
  via `wpctl` / `brightnessctl`), Q3 ok (hyprpaper, `Config.wallpaper` =
  `~/wps/kaiju.png`), Q4 ok (Zen browser), Q5 ok (steps doc; merge only after Alex
  says "switched"; font pass with screenshots).
- satsuma-design.md §3.7, §4.4, §6 Q6; docs/dependencies.md → Replaced; #31, #76
- Alex's live config, read only: `~/.config/hypr/{hyprland,autostart,vars}.lua`,
  `binds/noctalia.lua`, `binds/system.lua`, `hyprpaper.conf`
- Tokens used: none new. Mockups: bar-active.png, cards.png (font pass).

## Approach

1. hypr/satsuma.lua: `shellBinds` = Noctalia's binds not loaded
   (`package.loaded["binds.noctalia"] == nil`), so the repo never takes keys from a
   running Noctalia. Binds: SUPER+Space, SUPER+C, SUPER+Escape, SUPER+B, SUPER+I,
   volume / mute / brightness keys.
2. Shell: `ShellState.toggleCard(kind)` + IPC `toggleCard`; Overlay places a requested
   card on its pill (`ActiveBar.anchorOf`) at the bar's resting line, after the first
   layout.
3. Config: `browser` "zen" (desktop entry id of Zen Browser), `wallpaper`
   `/home/alex/wps/kaiju.png`. Fix the LockScreen comment nit from #76.
4. Docs: `docs/switch-over.md` (steps, check list, going back); design doc §3.7 and
   §4.4; dependencies.md (noctalia replaced; wpctl, brightnessctl, hyprpaper in use).
5. Font pass: live screenshots vs bar-active.png / cards.png; result in §6 Q6.

## New dependencies

- `hyprpaper` (extra repo): **not installed**. Noctalia drew the wallpaper, and §3.7
  keeps hyprpaper for it (Alex, Q3). Alex installs it (switch-over.md step 0; the
  agent can't use sudo).
- `wpctl` and `brightnessctl` are already installed; now recorded as in use.

## Edge cases to test

- Key-requested cards open from a closed overlay (first layout) and an open one; the
  same key closes the card.
- With `require("binds.noctalia")` still in Alex's config nothing changes for Alex.
- Alex's checklist in switch-over.md (after the switch).

## Open questions

None (Q1–Q5 answered). §6 Q6 proposal waits for Alex in the PR.
