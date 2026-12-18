# #138 — devlog

Newest entry first.

---

## 2026-12-18 — tests

- **Limit 8:** of the 63 images in `~/wps`, 18 fall back to green instead of 30: 13
  without a usable colour and 5 dull ones. None fails the contrast checks.
- **Zen:** in throwaway headless profiles, 12 of the listed pages (settings, add-ons, new
  tab, private browsing and others) have the palette's background and accent. A web page
  and its frames keep their own colours: `srcdoc`, blank, `about:BLANK` and other
  spellings, and a popup. Frames with `src="about:srcdoc"` can't be read from the page,
  so those are unchecked. On the new tab page the body text keeps Zen's own near-white.
  Not tested from the list: `settings`, `performance`, `sessionrestore`, `welcomeback`.
  **Not seen in Alex's own Zen:** it needs a restart.
- **Status:** a `config-xpui.ini` that is malformed or not valid UTF-8 no longer gives a
  traceback.

## 2026-12-18 — the rule reached into web pages (found in review)

**What happened:** `url-prefix("about:")` also matches `about:srcdoc` and `about:blank`,
the addresses of frames embedded in web pages. The palette overrode those frames' own
`--text-color`. My first test page had no frames.

**Why / decision:** excluding `blank` and `srcdoc` came first, but the second review got
past it with `about:BLANK`: Zen keeps the spelling the page wrote. The rule now lists
Zen's own pages by name instead. A page that isn't on the list keeps Zen's own colours.

## 2026-12-18 — the new tab page ignored the colours

**What happened:** importing `~/.cache/satsuma/theme/zen-content.css` by its full path
coloured the settings pages, but not the new tab, home and private browsing pages.

**Why / decision:** probably Zen's content sandbox: those pages run in a process that
can't read files outside the profile. With the same file inside `chrome/` they work, as a
copy and as a link. The link needs no extra step in the hook.

## 2026-12-18 — files outside the repo

- Zen profile, `chrome/userContent.css`: our import replaces Noctalia's
  (`userContent.css.bak`).
- Zen profile, `chrome/satsuma-content.css`: new link to the generated file. The spec's
  Permissions list doesn't name these two; Alex approved theming the `about:` pages.
- `~/.config/hypr/env.lua`: the `QT_STYLE_OVERRIDE` line is removed (`env.lua.bak`).
  For #129, approved by Alex; applies at the next login.

## 2026-12-18 — decisions

**Why / decision:** Alex: lower the dull limit to 8 (the spec's 16 was a starting value), and let Zen's `about:` pages follow
the wallpaper.

**Note:** after a new template is added, `satsuma-theme apply` has to run once;
`reapply` only runs the hooks again.
