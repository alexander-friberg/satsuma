# #100 — feat(hypr): v2 window frame

Issue: https://github.com/alexander-friberg/satsuma/issues/100
Branch: `feat/100-v2-window-frame`

## Goal

The Hyprland window border becomes v2's hairline: 1 px in white `.14`
(`glassBorderBar`) instead of 6 px `#909090` (Q1 → ok, v2/README.md Q3). Rounding
stays as it is now (10 since #109, power 4).

## References

- Design doc sections: §1.2 coloring ("the window border is a hairline too"), §3.2
  window frame, §4.5 Hyprland values
- Mockup files: `docs/design/bar-inactive.md` (frame), `docs/design/v2/README.md` Q3
- Tokens used: `strokeFrame` 6 → 1 (Q1); `glassBorderBar` white `.14` (exists; tokens.md
  already names it for "the window border (#100)"); `radiusFrame` 10,
  `radiusFramePower` 4 unchanged. `outline` stays: v1 parts (Chevron) still use it.
- Mockups to compare: none. v2's mockups don't draw a window (v2/README.md).

## Approach

1. `hypr/satsuma.lua`: `T.strokeFrame` 1; `T.glassBorderBar` `rgba(ffffff24)`
   (0.14 × 255 = 36 = 0x24) replaces `T.outline` for active and inactive border;
   `border_size = math.max(1, px(T.strokeFrame))`.
2. `shell/theme/Theme.qml`: mirror `strokeFrame` 1.
3. `docs/design/tokens.md`: `strokeFrame` 1, the `outline` notes no longer name the
   window border, the scale-1.6 example (border 4 → 1).
4. `satsuma-design.md` §3.2 and §4.5; `docs/design/bar-inactive.md`; the
   `hyprland-lua` skill's token table; v2/README.md Q3 points to #109 for rounding.
5. Check: `luac -p`, then a dry run with stubbed `hl.*` at scales 1, 1.25, 1.6, 2 and 3.
   Live reload waits for Alex (see devlog).

## New dependencies

None.

## Edge cases to test

- Scaling: a 1 px token would round to 0 above scale 2 (`px(1)` at 3 = 0), so the
  border is clamped to at least 1 (agent decision, Alex to confirm).
- Active and inactive windows: same colour (as before, with `outline`).
- Alex's lone-window rule (`~/.config/hypr/windowrules.lua`, border 0) still wins: a
  lone tiled window shows no border, as before.
- Alex's monitor is at scale 1.67: border 1, rounding 6.

## Open questions

None. Q1 answered (ok). Clamping to 1 is an agent decision (devlog).
