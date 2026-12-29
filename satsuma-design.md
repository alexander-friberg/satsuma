# Satsuma Design Document

A Hyprland desktop shell written in QML (Quickshell), with a Hyprland Lua config,
built issue by issue by agents following the procedure in section 2.

**Where things live**

| What | Where |
|---|---|
| This document (rules, behavior, process) | `satsuma-design.md` |
| Every color, size, font and timing | [`docs/design/tokens.md`](docs/design/tokens.md) |
| Mockups and their descriptions | [`docs/design/`](docs/design/) |
| Package list | [`docs/dependencies.md`](docs/dependencies.md) |
| One-time setup (tools, Claude Code trust, branch protection) | [`docs/setup.md`](docs/setup.md) |
| Per-issue plan and devlog | `docs/issues/<id>-<slug>/` |
| Backlog (source for GitHub issues) | [`docs/backlog/`](docs/backlog/README.md) |

If this document and a mockup disagree, this document wins. If this document and
`tokens.md` disagree on a value, `tokens.md` wins and the mismatch is reported.

---

## 1. Principles

### 1.1 Component design language

Satsuma follows the **v2 design** ([`docs/design/v2/README.md`](docs/design/v2/README.md),
Alex, #93): minimal, quiet, and purposeful, so a single glance tells you what a
component does. Surfaces are **frosted glass** (a dark translucent fill that
Hyprland blurs behind) with a **1 px hairline** border; there are no thick outlines.
State (hover, pressed, selected, open) is shown with **white fills**, never with a
ring or an outline.

Every visible element is built from the base components (`shell/components/`), as
specified in the v2 spec §6 and, for what v2 doesn't redraw, in
[`components.md`](docs/design/components.md) and
[`components-extended.md`](docs/design/components-extended.md). A new kind of
element needs a mockup or an explicit decision before it is built.

**Rounding:** fixed small radii: bar pills 10, cards 16 (launcher 20), notification
tiles 12, rows 8, segments 6–8, buttons 6, app chips 7. Fully round only where the
shape is the point: the search field, toggles, capsule sliders, icon chips, the arc
icons' hover circle and the workspace dots.

> **Migration (#94–#101):** until its issue moves it to v2, a component keeps its
> v1 look (outlines in `outline` at `stroke` 3, `radiusPill` in the bar,
> `radiusCard` 20 everywhere in a card). The v1 rule text is in git history and in
> the v1 mockup docs.

### 1.2 Coloring

v2 has **one colour**, `accent` (`#6d9863`: toggle on, an active icon chip). It
is dynamic: theme-sync (§3.8, #125) sets it to the wallpaper palette's `primary`, and
marks on it (the toggle's knob, the chip's icon) to `textOnAccent`, its `on_primary`.
Without a palette it stays `#6d9863`. The active window border is `accent` too (Alex,
#128); the inactive one is `#909090`.
Everything else is white or black at a fixed opacity, from tokens:

- Text: `textPrimary` (.92), `textSecondary` (.55, status, body, values),
  `textTertiary` (.45, section labels, hints, ages).
- Surfaces: `glassFill` (cards, launcher) and `glassFillBar` (bar pills), with the
  hairlines `glassBorder` / `glassBorderBar`; `separator` for 1 px rules.
- States: `fillTile`, `fillHover`, `fillControl`, `fillSelected`, `fillPressed`.
- Shadows: `shadowCard`, `shadowLauncher`; `shadowText` keeps text legible on the
  bare wallpaper.
- The battery-low state keeps `batteryLow` (`#986363`; Alex confirmed, #93).
- The window border is a hairline too (#100).

### 1.3 Flow and animations

The flow should be easy to follow with fluid animations, but animations must never
be slow. Fluidity does not mean slowness: it comes from the bounce and direction of
the motion. Animations should be tasteful but also playful, following a gentle curve
rather than a straight line.

In numbers:

- **Durations:** `durFast` 150 ms (hover, press, toggle), `durNormal` 250 ms (cards,
  state changes), `durClose` 200 ms (closing the active state, v2), `durMax` 350 ms
  as a hard ceiling, for sequences too.
- **Curves:** things appearing or growing use `Easing.OutBack` (overshoot 1.2).
  Things disappearing or shrinking use `Easing.OutCubic`. Linear easing is not allowed.
- **Sequences:** items in a group arrive one after another, 30 ms apart (`stagger`).
  Exits play together, without stagger.
- **Direction:** elements move from where they come from. A card grows out of the
  button that opened it, and the arc grows out of its peek.
- **Hyprland matches the shell:** window and layer animations use the same curves and
  durations (see 4.5), so windows and shell move alike.
- **Reduced motion:** one setting (`reducedMotion`) sets every duration to 0. Components
  must read durations from Theme for this to work.

### 1.4 Typography and icons

- One font family: **JetBrains Mono Nerd Font**, in four weights: 300 (the active
  clock), 400 (default), 500 (inactive clock, buttons, segments, a selected launcher
  result) and 600 (card titles, section labels, notification app names). v1's bold
  badge digits went with the badge (#98).
- v2 sizes: 11 (section labels, ages, hints), 12 (status, body, values), 13 (row
  labels, pill text), 14 (card titles), 18 (launcher input); clock 44 active, 15
  inactive. Exact uses: v2 spec §2 and tokens.md.
- Section labels are uppercase 11 / 600 in `textTertiary`.
- Icons: **Lucide** SVGs bundled in the repo, at 14–24 px with stroke 1.5–1.75
  (Lucide units) per the v2 spec, colored with the text tokens.
- Inside cards, sizes, gaps and paddings follow a **4 px grid** (`gridCard`); the
  bar keeps the 8 px grid.

### 1.5 Design tokens

Every value comes from [`docs/design/tokens.md`](docs/design/tokens.md). Sizes are px
at 1920 × 1080, and **one design px is one logical px**: Hyprland scales the shell by
the monitor's scale like every other app (Alex, #113; from #20 to #113 the shell
cancelled the scale and drew one design px per physical px, which was too small at
1.6). `scripts/run-shell.sh` starts it without `QT_SCALE_FACTOR`, so the session's
own value (for other Qt apps, #3) never reaches the shell. The Hyprland window frame
still divides its sizes by the scale (§4.5, #62; Alex tuned it that way, #109). New spacing follows an 8 px grid (4 px inside cards, v2). Component sizes measured from the
mockups stay as measured.

---

## 2. Implementation

### 2.1 Tools

The toolchain:

- QML, run by **Quickshell**
- Hyprland **0.55+**, configured in **Lua** (`hyprland.lua`)
- Claude (Claude Code), including the reviewer subagent
- Documentation (this file and `docs/`)
- Architecture rules and guidelines (section 4)

Other tools may come into use during implementation, but these are the foundation.

> These could be general utilities, or packages the shell needs such as QML image and
> video libraries. Every addition goes through `docs/dependencies.md` (see 2.3).

### 2.2 Agent SOP

Each step names the skill (`.claude/skills/`) that carries it out; see 2.7.

1. **Pick** an issue from GitHub Issues labelled `ready`.
2. **Plan** *(skill: `start-issue`)*. Read this document, `tokens.md` and the relevant
   `docs/design/*.md`, then write a plan to `docs/issues/<id>-<slug>/plan.md` using
   the template in `docs/issues/_template/`. This keeps the work reproducible and
   documented.
3. **Branch:** `feat/<id>-<slug>` (or `fix/`, `docs/`, `chore/`, see 2.4), and label
   the issue `in-progress` *(skill: `start-issue`)*.
4. **Implement** the feature *(skills: `quickshell-qml` for `shell/`,
   `hyprland-lua` for `hypr/`)*. For anything visible, run `visual-check` against the
   mockups before staging.
   > If anything out of the ordinary happens during implementation (a misunderstanding,
   > a new dependency, a deviation from the plan or mockup), record it in
   > `docs/issues/<id>-<slug>/devlog.md`.
5. **Review, then commit.** Stage the change, then run the `reviewer` subagent
   (`.claude/agents/reviewer.md`). It reviews exactly what is staged and records its
   verdict. Fix findings, stage again and re-review until it passes, then commit. A
   hook enforces this (see 2.6): `git commit` is blocked without a PASS for the
   current staged changes. Findings deliberately deferred go in the devlog. Push the
   feature branch freely.
6. **Test** against the Definition of done (2.5), including edge cases.
7. **Pull request** *(skill: `open-pr`)*. Open a PR into `main` with the standard
   body: issue link, summary, plan/devlog/screenshot links, DoD checklist with
   evidence.
8. **Approval and merge** *(skill: `open-pr`)*. Present the PR to Alex and ask. Only
   after an explicit yes run `gh pr merge --squash --delete-branch`. Claude Code will
   also prompt Alex for that command.

### 2.3 Agent decorum

- When something is unclear or not defined in the documentation, ask Alex. Don't
  guess, and don't fill gaps with defaults.
- Never hardcode a value that should be a token. If a needed token is missing, ask
  for it rather than inventing one.
- Installing a package: add it to `docs/dependencies.md` (name, purpose, required or
  optional) and explain in the issue's devlog why it was needed.
- For Hyprland, check the wiki for the installed version before writing config; the Lua
  API is new and still changing.

### 2.4 Git conventions

- Issues live in GitHub Issues. Each branch and plan folder is named after an issue.
- Issue labels drive the workflow: `ready` (agents may pick it up), `in-progress`
  (claimed), `needs-alex` (waiting for Alex), `blocked` (waiting on something else).
  A dependency is written in the issue body as `depends on #N`.
- PRs are squash-merged, and the branch is deleted after merge.
- Branches: `<type>/<id>-<slug>`, e.g. `feat/12-arc-launcher`.
- Commits: Conventional Commits, scoped by module:
  `feat(bar): add workspace dots`, `fix(theme): correct outline opacity`,
  `docs(design): add slider mockup notes`.
- `main` is always working. Nothing is merged without approval.
- Never `git commit -a`; stage explicitly so the review covers exactly what gets
  committed.

### 2.5 Definition of done

An issue is done when **all** of these hold:

- [ ] Behavior matches the issue, this document and the relevant mockup `.md`.
- [ ] No hardcoded colors, sizes, fonts or durations; everything goes through `Theme`.
- [ ] Animations follow 1.3, including `reducedMotion`.
- [ ] `scripts/lint.sh` (the Qt 6 `qmllint`) passes with no warnings on changed files. One known exception:
      `Type <Name> not declared as singleton in qmldir but using pragma Singleton`
      on Quickshell singletons. Quickshell generates that qmldir itself and qmllint
      can't see it (and the warning can't be silenced inline); see the #1 devlog.
- [ ] For visible changes: `visual-check` done, screenshots in the issue folder,
      differences fixed or explained in the devlog.
- [ ] Edge cases tested where relevant:
  - no battery present
  - network down / Bluetooth adapter missing
  - a second monitor connected and disconnected while running
  - a flood of notifications (20+ in a few seconds)
  - empty workspace / workspace with many windows
  - monitor scale ≠ 1
- [ ] Reviewer subagent has passed the change.
- [ ] `plan.md` reflects what was actually built; `devlog.md` and `dependencies.md` are
      up to date.
- [ ] Alex has approved.

### 2.6 Agent permissions and guardrails

Agents have real git control in this repo, with three layers keeping it safe. The
one-time setup for all of them is in [`docs/setup.md`](docs/setup.md).

| Layer | Where | What it does |
|---|---|---|
| Permission rules | `.claude/settings.json` | **Allowed without asking:** status/diff/log, switch branches, add, commit, push, open and view PRs, view/label/comment on issues, linting (`scripts/lint.sh`), running the dev shell (`qs`), screenshots (`grim`), read-only `hyprctl` queries. **Always asks Alex:** `gh pr merge`, `git merge`, `git rebase`, `git reset --hard`, deleting branches, `hyprctl reload`/`dispatch`/`keyword`. **Refused:** force push, pushing to `main`, deleting the repo, `sudo`, editing the review records. |
| Review gate | `.claude/hooks/require-review.sh` | Blocks `git commit` unless the reviewer recorded PASS for exactly the staged diff (compared by SHA-256). Also blocks `commit -a` and staging inside the commit command. |
| Branch protection | GitHub ruleset on `main` | Changes only through a PR, no force pushes, no deletion. Holds even if something gets past the rules above. |

Limits worth knowing:

- Permission rules match command text, so they're a guide rail, not a wall. Branch
  protection is the wall for `main`.
- The review gate stops forgotten or stale reviews. It can't stop an agent that
  deliberately writes the verdict file through a shell. `CLAUDE.md` forbids that,
  and `.claude/review/log` keeps a timestamped trail of every recorded verdict to
  check against the session.
- These rules and the hook apply when Claude Code runs locally from the repo root.
  Cloud sessions inside a project's threads don't read the repo's
  `.claude/settings.json`.
- `sudo` is refused outright: installing system packages is always Alex's job.

### 2.7 Skills and autopilot

Skills in `.claude/skills/` hold the step-by-step "how" for this repo. They point
back to this document for the rules; if a skill and this document disagree, this
document wins and the skill gets fixed.

| Skill | Used for | SOP step |
|---|---|---|
| `start-issue` | Read issue, gather docs, write plan, branch, flag questions | 1–3 |
| `quickshell-qml` | Writing, running and debugging `shell/` | 4 |
| `hyprland-lua` | Changing `hypr/` safely in Alex's live session | 4 |
| `visual-check` | Screenshot vs mockup comparison | 4, DoD |
| `open-pr` | PR body, DoD evidence, asking for merge | 7–8 |
| `autopilot` | Runs the whole loop over `ready` issues until a stop point | all |

**Autopilot** starts only when Alex asks for it (`/autopilot`). It takes the oldest
`ready` issue, runs the SOP end to end, opens the PR, and continues with the next one
after the merge. It stops and reports (issue comment + message, label `needs-alex`)
at these points:

| | Stop point |
|---|---|
| S1 | Anything unclear or undefined, §6 open questions, missing token or mockup |
| S2 | PR ready: merge approval |
| S3 | Reviewer fails the same change 3 times in a row, or a finding is disputed |
| S4 | A system package or `sudo` is needed |
| S5 | Changes outside the repo or to Alex's live config |
| S6 | Unexpected repo state or errors it doesn't understand |
| S7 | No `ready` issues left |

---

## 3. Shell behavior

### 3.1 States

The shell has two states. Details and the transition steps are in
[`bar-inactive.md`](docs/design/bar-inactive.md) and
[`bar-active.md`](docs/design/bar-active.md).

| | Inactive (normal use) | Active (overlay) |
|---|---|---|
| Desktop | Windows visible, framed by their border | Blurred and dimmed |
| Bottom-left | Compact clock, battery, Wi-Fi | Battery, mail (notifications) |
| Bottom-center | Arc peek + chevron | Arc launcher + large clock |
| Bottom-right | – | Quick settings, power |
| Top | Workspace dots | Workspace dots |

- **Open:** click the chevron/arc peek. Optionally, hover the bottom screen edge
  (`revealOnEdgeHover`, default off).
- **Close:** click empty space, press `Esc`, or launch an app from the arc (click, or
  keys 1–5, #117).
- **One bar** (Alex, #86): both states are the same bar, whose elements change in
  place (`satsuma-bar`); the active state's dim and blur are a separate layer behind
  it (`satsuma-overlay`).

### 3.2 Window frame

The rounded frame in the mockups is the **Hyprland window border**, not a shell
surface: a hairline border `strokeFrame` 1, `accent` on the active window and
`frameInactive` `#909090` on the others (#128; was `glassBorderBar`), window rounding `radiusFrame` 10,
`gapsOut` 16 around windows. The bar's surfaces (dots, compact status) reserve their
own strip with a layer-shell exclusive zone, so windows clear them only while the bar
runs. The frame therefore only appears when a window is open.

### 3.3 Bar modules

| Module | Behavior |
|---|---|
| Workspace dots | Dots for occupied workspaces plus the active one. Click to switch, scroll to cycle. On every monitor. |
| Clock | `HH:mm`, 24-hour. Moves between compact and large position on state change. |
| Battery | Hidden without a battery. Shows charging state. `batteryLow` color under 15%. Click opens the Battery card (charge, health, power profile). |
| Notifications (mail) | Replaces Mako. The unread count as text in the mail pill (v2, no badge). Click opens the notification card. New ones also pop up top-right for 5 s (#119, `notification-popup.md`). |
| Arc launcher | Five apps from a config list (browser, terminal, files, music, settings). Hover shows a circle and the app's name; click launches and closes the overlay. Keys 1–5 launch them left → right the same way (#117). |
| Quick settings | **Click:** Bluetooth / Wi-Fi toggle on/off, volume toggles mute, brightness toggles night mode. **Scroll:** volume / brightness ±5%. **Right-click:** opens that segment's card, centred on the segment. |
| Power | Opens a card: lock (Satsuma's lock screen, `docs/design/lock-screen.md`), log out, suspend, reboot, shut down. **Every action runs immediately on click, with no confirmation.** |

### 3.4 Cards

Every popup is a `Card`: title, divider, body. App windows are not decorated. One
exception: notification popups are single glass notification tiles, top-right
(Alex, #119; [`notification-popup.md`](docs/design/notification-popup.md)).
Cards grow out of the element that opened them, above the bar, and only **one card
is open at a time**.

- Title row (v2, Alex on #96 Q1): title, then an optional trailing element (a
  toggle, a value, a text button), then the close `x`. **Toggle cards** (Wi-Fi,
  Bluetooth) have their master toggle as the trailing element, before the `x`. No
  window controls (expand / minimize / exit) and no hamburger. The **launcher**
  shows its search field there instead of a title.
- Every card and its contents: v2 spec §7 ([`v2/README.md`](docs/design/v2/README.md)),
  built in #96; until then [`cards.md`](docs/design/cards.md). The Display card's
  warmth slider is always shown, greyed out while night mode is off (Alex on #96
  Q2). The Battery card hides the charge-cycles row when the hardware doesn't
  report it.
- Distance to the bar: 24 in v1, 12 in v2 (#96).

### 3.5 App launcher card

Replaces Wofi. A separate card with its own keybind (independent of the active
state). The search field sits in the title slot and has focus immediately; results
are list rows filtered from installed desktop applications, the most used first while
the search is empty (#151). ↑/↓ select, Enter launches, `Esc` closes. 640 wide, centered on the focused monitor. Details:
[`context-launcher.md`](docs/design/context-launcher.md).

### 3.6 Multiple monitors

- The **primary** monitor gets the full shell (both states, arc, cards).
- **Other monitors** get workspace dots and compact status only.

### 3.7 What the shell replaces

Alex ran **Noctalia** (one Quickshell shell for all of these), not Waybar, Mako and
Wofi (#32 Q1). Steps: `docs/switch-over.md`.

| Tool | Status |
|---|---|
| Noctalia bar | Replaced by the bar |
| Noctalia notifications | Replaced by the notification center |
| Noctalia launcher | Replaced by the app launcher card |
| Noctalia control center, session menu | Replaced by the quick-settings cards and the power card |
| Noctalia wallpaper | Replaced by Hyprpaper (kept, draws the wallpaper; #32 Q3) |
| Noctalia wallpaper picker | Replaced by **waypaper** (Alex, #121); its `post_command` runs `scripts/satsuma-theme apply` (§3.8) |
| Noctalia extras (calendar, settings, bar toggle, Alt+Tab switcher, plugins) | Dropped (#32 Q1); new issues if wanted |

---

### 3.8 Theme sync

The whole desktop takes its colours from the wallpaper (Alex;
[spec](docs/design/satsuma-theme/satsuma-theme.md), #125–#131). **matugen** is the only
colour engine (tonal spot, always dark) and no target computes its own colours.

- `scripts/satsuma-theme` (`apply`, `color`, `reapply`, `lock`, `unlock`, `status`) is
  the only entry point. waypaper's `post_command` calls `apply`; Hyprland's start calls
  `reapply`, which uses the cached files.
- matugen renders `theme/templates/` (listed in `theme/matugen.toml`) into
  `~/.cache/satsuma/theme/`. Each app includes its generated file from there.
- Dull wallpapers (HCT chroma under 8, or no usable colour) and palettes that fail the
  contrast checks use the palette of `#6d9863`.
- Each target has a hook with a timeout; one that fails or isn't running never stops
  the others. Log: `~/.local/state/satsuma/theme.log`.
- Roles: tokens.md → Theme-sync roles.

| Target | Generated file | Included by | Live |
|---|---|---|---|
| Shell | `palette.json` | `Config.qml` | IPC `reloadTheme` |
| kitty (#126) | `kitty.conf` | `~/.config/kitty/kitty.conf` | `SIGUSR1`; ANSI 0–15 are fixed |
| tmux (#126) | `colors.tmux` | `~/.tmux.conf` | `tmux source-file` |
| Neovim (#127) | `nvim.lua` | `~/.config/nvim/init.lua` | `SIGUSR1` (`Signal` autocmd); accent groups only |
| Window border (#128) | `hypr.lua` | `hypr/satsuma.lua` | `hyprctl eval`, only the active border, no reload |
| Zen (#130) | `zen.css` | the profile's `chrome/userChrome.css` | No: on Zen's next restart |
| Zen's `about:` pages (#138) | `zen-content.css` | the profile's `chrome/userContent.css`, through a link in `chrome/` | No: on Zen's next restart |
| GTK 3 and 4 (#129) | `gtk.css` | `~/.config/gtk-{3,4}.0/gtk.css`, after glyph's theme | No: newly opened apps |
| Qt 6 (#129) | `qt6ct.conf` | `~/.config/qt6ct/qt6ct.conf` | No: newly opened apps |
| Spotify (#131) | `spotify.ini` | the active spicetify theme's `color.ini` (link) | No: on Spotify's next start (`spicetify refresh -n`) |

## 4. Architecture

### 4.1 Stack and versions

- Quickshell: version pinned in `docs/dependencies.md` once set up.
- Hyprland: 0.55 or newer (Lua config). Record the exact tested version in
  `docs/dependencies.md`.

### 4.2 Repository layout

```
satsuma/
├── CLAUDE.md                 # agent entry point → this document
├── satsuma-design.md         # this document
├── shell/                    # Quickshell config (entry: shell.qml)
│   ├── shell.qml
│   ├── theme/Theme.qml       # singleton, mirrors docs/design/tokens.md
│   ├── components/           # Pill, Toggle, Chevron, IconButton, Card, …
│   ├── modules/              # Bar, WorkspaceDots, ArcLauncher, QuickSettings, …
│   ├── services/             # data only: Battery, Network, Audio, Notifications, …
│   ├── config/               # user settings: launcher apps, revealOnEdgeHover, reducedMotion
│   └── assets/icons/         # Lucide SVGs
├── hypr/                     # hyprland.lua + required modules
├── theme/                    # theme-sync: matugen.toml + templates/ (§3.8, #125)
├── scripts/create-issues.sh  # creates GitHub issues from docs/backlog/
├── scripts/satsuma-theme     # theme-sync CLI, waypaper's post_command (§3.8, #125)
├── scripts/open-questions.sh # open questions to Alex + replies (autopilot)
├── docs/
│   ├── design/               # mockups, their .md files, tokens.md
│   ├── issues/<id>-<slug>/   # plan.md, devlog.md, screenshots/
│   ├── backlog/              # one file per planned issue → scripts/create-issues.sh
│   ├── issues/_template/
│   ├── dependencies.md
│   └── setup.md              # one-time setup: tools, trust, branch protection
└── .claude/
    ├── settings.json         # permission rules + review gate hook (2.6)
    ├── agents/               # reviewer.md, question-checker.md (Haiku)
    ├── skills/               # start-issue, quickshell-qml, hyprland-lua,
    │                         # visual-check, open-pr, autopilot (2.7)
    ├── hooks/require-review.sh
    ├── scripts/record-review.sh
    └── review/               # local verdict + log, git-ignored
```

### 4.3 Architecture rules

1. **Theme is the only source of values.** `Theme.qml` is a singleton that mirrors
   `tokens.md`. Components never contain a literal color, size, font or duration.
   This is strict: the reviewer rejects violations.
2. **Build once, reuse.** Base components (`components/`) are the only things that
   draw outlines and fills. Modules compose them and never re-implement them.
3. **Layers point one way:** `components` know only `Theme`;
   `services` expose data and have no visuals; `modules` combine services and
   components. Nothing imports upward. `Theme` reads only `Config` (for
   `reducedMotion`, decided by Alex in #2; and the palette's `accent` and `textOnAccent`, #125).
4. **Config is separate from code.** Things a user would change (launcher apps,
   reveal-on-hover, reduced motion) live in `shell/config/`, not in components.

### 4.4 Shell ↔ Hyprland

- Workspace and monitor data come from Quickshell's Hyprland integration, not from
  polling `hyprctl`.
- Keybinds in `hypr/` that need the shell (e.g. the app launcher card) call into
  Quickshell over its IPC. Shell keys (#32): SUPER+Space launcher, SUPER+Tab overlay
  (was SUPER+C until #109), SUPER+Escape power card, SUPER+B Bluetooth card, SUPER+I
  Wi-Fi card (`toggleCard`, placed on its pill); volume and brightness keys use `wpctl`
  and `brightnessctl`. SUPER+T opens `kitty herdr` (#109). They are bound only while
  Noctalia's binds aren't loaded.
- Shell layers use fixed namespaces (e.g. `satsuma-bar`, `satsuma-overlay`, `satsuma-card`)
  so Hyprland layer rules can target them.

### 4.5 Hyprland values from tokens

| Token | Hyprland setting |
|---|---|
| `strokeFrame` 1 | `general.border_size`, at least 1 after scaling (#100) |
| `accent` | `general["col.active_border"]`, from the palette's `hypr.lua` (§3.8, #128; was `glassBorderBar`) |
| `frameInactive` `#909090` | `general["col.inactive_border"]` (#128; was `glassBorderBar`) |
| `radiusFrame` 10 | `decoration.rounding`, every window incl. floating and dialogs (Alex, #9; 10 since #109) |
| `radiusFramePower` 4 | `decoration.rounding_power`: boxier squircle corners (Alex, #85) |
| `gapsOut` 16 | `general.gaps_out` (all sides; the bar reserves its own space) |
| `easeEnter` / `easeExit` | `hl.curve("satsuma_enter", …)` / `hl.curve("satsuma_exit", …)`, beziers in tokens.md |
| `durFast` / `durNormal` / `durMax` | animation `speed` 1.5 / 2.5 / 3.5 (deciseconds) |
| Active-state blur | `hl.layer_rule` on the `satsuma-overlay` namespace with `blur = true` (plus `ignore_alpha` so transparent areas aren't blurred) |

Sizes go through `px()` in `hypr/satsuma.lua`: divided by the monitor scale, so the
frame is 1:1 with the mockups in physical px (#62). Since #113 the shell follows the
scale instead (§1.5); the frame keeps the values Alex tuned (#109).

Check the exact call signatures against the wiki for the installed Hyprland version
before writing them (2.3).

---

## 5. Reference material

Mockups and general designs live in `docs/design/`, named in kebab-case. Each image
has a `.md` file of the same name describing sizes, rounding, behavior and anything
else needed to make an informed decision. Shared values live in `tokens.md`, not in
the per-image files.

| File | Content |
|---|---|
| `overview.png` / `.md` | All mockups on one sheet. For orientation only, don't measure from it. |
| `components.png` / `.md` | Base components: pill, toggle, chevron, close `x`, card (v2 parts per the v2 spec). |
| `bar-active.png` / `.md` | Active state: overlay, arc launcher, quick settings, transition. |
| `bar-inactive.png` / `.md` | Inactive state: window frame, workspace dots, compact status, pull-up hint. |
| `components-extended.png` / `.md` | Slider, meter, search field, list row, notification tile, segmented control; the v1 inner radius rule. |
| `cards.png` / `.md` | Every card: notifications (+ empty), volume, brightness, power, Wi-Fi, Bluetooth, battery. |
| `context-volume-card.png` / `.md` | How a card sits over the active bar. |
| `context-launcher.png` / `.md` | The app launcher card. |
| `notification-popup.md` | Notification popups (no mockup; v2 parts, #119). |
| `tokens.md` | Every color, size, font, icon and motion value. |
| `v2/` (`README.md` + 7 mockups) | **The v2 redesign** (Alex, #93): glass and hairlines, smaller type, the growing arc, v2 card components, every card, the launcher. Wins over the v1 files above for everything it shows; implemented by #94–#101. |

New mockups follow the same pattern: `<name>.png` + `<name>.md`, referencing tokens.
v2's mockups share one spec (`v2/README.md`) instead of one `.md` per image.

---

## 6. Open questions

Agents must ask before relying on any question here that isn't marked decided. All are
decided as of 2026-12-18 (#142).

1. ~~**Keybind to open the active state.**~~ **Decided (#20):** the shell adds no
   keybind; it exposes `qs ipc call satsuma toggleOverlay`, which Alex binds if wanted.
2. ~~**Keybind for the app launcher card.**~~ **Decided (#31):** `SUPER + Space`
   (Alex on #31); bound in `hypr/satsuma.lua` from the switch-over (#32) on.
3. ~~**Arc apps**~~ **Decided (#21):** config variables `browser` (firefox), `terminal`
   (kitty), `filebrowser` (thunar), `musicplayer` (spotify), `settings` (placeholder,
   set later), left → right.
4. ~~**Window rounding of 56 applies to every window**~~ **Decided (#9):** one
   rounding on every window, floating ones and dialogs included. **Changed (#109):**
   Alex set it to 10 (was 56).
5. ~~**`wallpaperDim` strength**~~ **Decided (#20):** start at 40% (`#66000000`); Alex
   tunes it by eye from a screenshot.
6. ~~**Font sizes in mono**~~ **Decided (#142):** keep every size (Alex, 2026-12-18).
   Checked in #32: card titles (32) match cards.png
   (drawn in mono). The large clock (64) has the mockup's digit height (≈ 44 vs 42 px)
   but is ≈ 15 % wider, because bar-active.png draws it in a proportional face.
   Since #87 the active clock is 48 (minimal bar) and 64 is the
   lock screen's clock (`fontClockLock`). Since v2 (#98, #101) both are 44 / 300
   (`fontClockLarge`); `fontClockLock` is gone.
7. ~~**Layer rule 4.3.3** (one-way layers)~~ **Decided (#142):** confirmed by Alex on
   2026-12-18.
8. ~~**Exact `gaps_out`**~~ **Decided (#9):** `gapsOut` 16 on all sides; the bar's
   surfaces reserve their space with an exclusive zone (Alex, after trying 88 / 24).
