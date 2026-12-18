# #131 — Spotify: where it stands

**Pinned by Alex on 2026-12-18.** The issue stays open.

## Works

- Spotify is patched with spicetify, and every wallpaper change writes the palette to its
  colour file (`spicetify refresh -n`).
- `satsuma-theme status` warns when a Spotify update removed the patch. Fix: close Spotify
  and run `spicetify backup apply -n`.

## Doesn't work yet

- **Spotify was green, not the wallpaper's colour** (before the live test). Alex said this
  is perhaps because of a TUI look they chose. Untested guess: it was chosen in
  Marketplace, and its colours override the palette.
- **Live colours are unproven.** The test extension `satsuma-live.js` re-reads the colour
  file every 2 seconds. In the one live test (blue for 15 s, then gold) its renderer
  process stayed the same, so Spotify didn't restart. A page reload isn't ruled out.
  Nobody has confirmed whether its colours changed.
- **Playback may pause on a colour change.** Spotify was paused at the start and began
  playing about 12 s into blue. It paused within about 3 s of the switch back to gold, and
  played again at the next check, 3 s later. Whether Alex pressed anything isn't known.

## Installed outside the repo

- `~/.config/spicetify/Extensions/satsuma-live.js` (the only copy besides the one in
  Spotify's own folder; not in the repo)
- `~/.config/spicetify/config-xpui.ini`: `extensions = satsuma-live.js`
  (backup: `config-xpui.ini.bak`)

To remove it: close Spotify, then run
`spicetify config extensions satsuma-live.js-` and `spicetify apply -n`. The file in
`Extensions/` stays.

## Next steps

1. With music playing and nobody touching playback, switch colours twice. Note the colour
   each time, whether the music pauses and whether the window reloads.
2. If it pauses: find out whether the extension or `spicetify refresh` causes it. Remove
   the extension if it's the cause.
3. If it stays green: find out where the green comes from (Marketplace is the guess), then
   make the palette win and keep the TUI look.
4. When both work: move the extension into the repo, link it, and update design doc §3.8
   (Spotify is listed as "on next start").

SUPER + S shows Spotify. Started from the launcher, it opens on a hidden workspace.
