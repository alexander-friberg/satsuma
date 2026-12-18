# #138 — feat(theme): dull limit 8, Zen's about: pages, status fix

Issue: https://github.com/alexander-friberg/satsuma/issues/138
Branch: `feat/138-theme-follow-ups`

## Goal

Three follow-ups to theme-sync: more wallpapers keep their own colours, Zen's own pages
match its toolbar, and `satsuma-theme status` survives a malformed spicetify config.

## References

- Spec: `docs/design/satsuma-theme/satsuma-theme.md` (dull wallpapers, Zen Browser)
- Design doc §3.8; tokens.md → Theme-sync roles
- Mockups to compare: none

## Approach

1. `DULL_CHROMA` 16 → 8 in `scripts/satsuma-theme`; design doc §3.8.
2. `theme/templates/zen-content.css`, listed in `theme/matugen.toml`; imported by the
   profile's `chrome/userContent.css`. The rule lists Zen's own pages by name, since
   web pages embed frames with other `about:` addresses.
3. `status()` also catches `configparser.Error` and `ValueError` (not valid UTF-8).

## New dependencies

None.

## Edge cases to test

All of `~/wps` at the new limit, contrast included; settings, add-ons, new tab and
private pages; a normal web page and the frames in it stay untouched; a malformed `config-xpui.ini`.

## Open questions

None. Alex decided the limit and the `about:` pages on 2026-12-18.
