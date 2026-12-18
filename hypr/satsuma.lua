-- Satsuma: window frame, animations and shell layer rules (#9).
--
-- Every value comes from docs/design/tokens.md (design doc §4.5); sizes are drawn
-- 1:1 with the mockups (#62). Load it last in
-- ~/.config/hypr/hyprland.lua, after anything that sets borders or animations
-- (e.g. Noctalia's apply_theme), so these values win:
--
--   pcall(require, "/home/alex/projects/satsuma/hypr/satsuma")
--
-- Checked against Hyprland 0.57.2 (wiki source at the release, stubs in
-- /usr/share/hypr/stubs/hl.meta.lua).

-- ── Tokens (mirror tokens.md; Hyprland units) ──────────────────────────────────
local T = {
    strokeFrame   = 1,                  -- general.border_size (hairline, #100)
    accent        = "rgb(6d9863)",      -- active border without a palette (#128)
    frameInactive = "rgb(909090)",      -- inactive border (Alex, theme-sync spec)
    radiusFrame   = 10,                 -- decoration.rounding
    radiusFramePower = 4,               -- decoration.rounding_power (squircle, #85)
    gapsOut       = 16,                 -- all sides; the bar reserves its own space
    -- easeEnter = OutBack (overshoot 1.2), easeExit = OutCubic
    easeEnter     = { { 0.34, 1.56 }, { 0.64, 1 } },
    easeExit      = { { 0.33, 1 }, { 0.68, 1 } },
    -- Durations in deciseconds (1 = 100 ms)
    durFast       = 1.5,                -- 150 ms
    durNormal     = 2.5,                -- 250 ms
    popin         = "popin 92%",        -- scaleCardOpen 0.92
}

-- ── 1:1 with the mockups ───────────────────────────────────────────────────────
-- Frame sizes are physical px (#62; the shell follows the scale since #113, design
-- doc §1.5); Hyprland's are logical, so divide
-- by the monitor scale (focused monitor; mixed scales aren't handled yet, #32).
-- Re-read on every reload, not when the scale changes at runtime.
-- On a cold start the monitors may not exist yet: then scale 1 until the next reload.
local function monitorScale()
    local monitors = hl.get_monitors()
    for _, m in ipairs(monitors) do
        if m.focused then return m.scale end
    end
    return monitors[1] and monitors[1].scale or 1
end

local scale = monitorScale()

local function px(v)
    return math.floor(v / scale + 0.5)
end

-- ── Theme sync ─────────────────────────────────────────────────────────────────
-- The active border is the wallpaper palette's accent (design doc §3.8, #128).
-- satsuma-theme sets it at runtime; this is for config loads. No or a bad file: `accent`.
local function activeBorder()
    local cache = os.getenv("XDG_CACHE_HOME") or (os.getenv("HOME") .. "/.cache")
    local ok, theme = pcall(dofile, cache .. "/satsuma/theme/hypr.lua")
    local color = ok and type(theme) == "table" and theme.active_border
    if type(color) == "string" and color:match("^rgb%(%x%x%x%x%x%x%)$") then
        return color
    end
    return T.accent
end

-- At login, theme everything from the cached palette (#125).
hl.on("hyprland.start", function()
    hl.exec_cmd("/home/alex/projects/satsuma/scripts/satsuma-theme reapply")
end)

-- ── Window frame ───────────────────────────────────────────────────────────────
hl.config({
    general = {
        -- At least 1: a hairline would round to 0 on scales above 2.
        border_size = math.max(1, px(T.strokeFrame)),
        col = {
            active_border   = activeBorder(),
            inactive_border = T.frameInactive,
        },
        gaps_out = px(T.gapsOut),
    },
    decoration = {
        rounding = px(T.radiusFrame),
        -- Boxier corners (Alex, #85): 2 is a circular arc; higher keeps the edge
        -- straight longer and turns later.
        rounding_power = T.radiusFramePower,
    },
    -- Safety for the lock screen (#76): if the shell dies while locked, a restarted
    -- shell can take the lock over (`satsuma lock` again) instead of leaving the
    -- session dead. Hyprland has no force-unlock.
    misc = {
        allow_session_lock_restore = true,
    },
})

-- ── Curves and animations ──────────────────────────────────────────────────────
hl.curve("satsuma_enter", { type = "bezier", points = T.easeEnter })
hl.curve("satsuma_exit",  { type = "bezier", points = T.easeExit })

local function anim(leaf, bezier, speed, style)
    hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = bezier, style = style })
end

-- Appearing or moving into place: easeEnter. Closing, fading, colour: easeExit.
-- Leaves set explicitly elsewhere don't inherit from their parent, so each is set.
anim("windows",       "satsuma_enter", T.durNormal, T.popin)
anim("windowsIn",     "satsuma_enter", T.durNormal, T.popin)
anim("windowsOut",    "satsuma_exit",  T.durFast,   T.popin)
anim("fade",          "satsuma_exit",  T.durFast)
anim("fadeIn",        "satsuma_exit",  T.durFast)
anim("fadeOut",       "satsuma_exit",  T.durFast)
anim("border",        "satsuma_exit",  T.durFast)
anim("workspaces",    "satsuma_exit",  T.durNormal, "fade")
anim("workspacesIn",  "satsuma_exit",  T.durNormal, "fade")
anim("workspacesOut", "satsuma_exit",  T.durNormal, "fade")

-- ── Shell layers ───────────────────────────────────────────────────────────────
-- The shell animates its own surfaces; Hyprland's layer animations would stack on
-- top (and may be linear, rule 1.3). One rule per layer (#20: the overlay showed no
-- blur while it matched two rules).
hl.layer_rule({
    name    = "satsuma-no-anim",
    match   = { namespace = "^satsuma-dots$" },
    no_anim = true,
})

-- v2 glass (#94, v2/README.md §9): the bar pills, cards, the launcher and the
-- notification popups (#119) are translucent glass that Hyprland blurs behind.
-- ignore_alpha 0.42 blurs only behind pixels at least that opaque: the glass fills
-- (.45, .72) and solid text, but not fully transparent areas, shadows (≤ .40) or
-- text-shadow fringes (.35).
hl.layer_rule({
    name         = "satsuma-glass",
    match        = { namespace = "^satsuma-(bar|card|launcher|popup)$" },
    no_anim      = true,
    blur         = true,
    ignore_alpha = 0.42,
})

-- Active state: blur behind the overlay, not behind its fully transparent areas.
hl.layer_rule({
    name         = "satsuma-overlay",
    match        = { namespace = "^satsuma-overlay$" },
    no_anim      = true,
    blur         = true,
    ignore_alpha = 0,
})

-- ── Shell keybinds ─────────────────────────────────────────────────────────────
-- The shell's keys (#31, #32; Alex, #32 Q2). They switch on once Noctalia's binds are
-- no longer loaded (docs/switch-over.md, step 2), so this file never takes keys away
-- from a running Noctalia.
local shellBinds = package.loaded["binds.noctalia"] == nil
local shell = "qs -p /home/alex/projects/satsuma/shell ipc call satsuma "

local function shellKey(keys, dispatcher)
    hl.unbind(keys)
    hl.bind(keys, dispatcher)
end

if shellBinds then
    shellKey("SUPER + SPACE",  hl.dsp.exec_cmd(shell .. "toggleLauncher"))   -- §6 Q2
    shellKey("SUPER + Tab",    hl.dsp.exec_cmd(shell .. "toggleOverlay"))   -- #109
    shellKey("SUPER + T",      hl.dsp.exec_cmd("kitty herdr"))              -- #109
    shellKey("SUPER + ESCAPE", hl.dsp.exec_cmd(shell .. "toggleCard power"))
    shellKey("SUPER + B",      hl.dsp.exec_cmd(shell .. "toggleCard bluetooth"))
    shellKey("SUPER + I",      hl.dsp.exec_cmd(shell .. "toggleCard wifi"))
    -- Media keys: the system tools; the shell's services follow the change.
    shellKey("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"))
    shellKey("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
    shellKey("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
    shellKey("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"))
    shellKey("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"))
end
