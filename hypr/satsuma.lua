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
    strokeFrame   = 6,                  -- general.border_size
    outline       = "rgba(909090ff)",   -- #909090, Hyprland writes RRGGBBAA
    radiusFrame   = 56,                 -- decoration.rounding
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
-- Token sizes are physical px (design doc §1.5); Hyprland's are logical, so divide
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

-- ── Window frame ───────────────────────────────────────────────────────────────
hl.config({
    general = {
        border_size = px(T.strokeFrame),
        col = {
            active_border   = T.outline,
            inactive_border = T.outline,
        },
        gaps_out = px(T.gapsOut),
    },
    decoration = {
        rounding = px(T.radiusFrame),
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
    match   = { namespace = "^satsuma-(bar|dots|card|launcher)$" },
    no_anim = true,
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
-- SUPER + Space opens the app launcher (design doc §6 Q2, #31). Off until the
-- switch-over (#32): today the shell isn't running at login and Noctalia's launcher
-- owns SUPER + Space, so binding it now would take that key away from Alex.
local shellBinds = false
local shell = "qs -p /home/alex/projects/satsuma/shell ipc call satsuma "

if shellBinds then
    hl.unbind("SUPER + SPACE")
    hl.bind("SUPER + SPACE", hl.dsp.exec_cmd(shell .. "toggleLauncher"))
end
