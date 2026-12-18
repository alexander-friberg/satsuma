pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// User settings (design doc §4.3.4). Change values here, not in components.
Singleton {
    id: root

    // Sets every Theme duration to 0 (design doc §1.3).
    property bool reducedMotion: false

    // Hovering the bottom screen edge opens the active state (design doc §3.1).
    property bool revealOnEdgeHover: false

    // Monitor that gets the full shell (design doc §3.6), by Hyprland name, e.g.
    // "eDP-1". Empty: the monitor with the lowest Hyprland id.
    property string primaryMonitor: ""

    // Night mode colour temperature in Kelvin: warmth 0% → nightCoolest,
    // 100% → nightWarmest (hyprsunset).
    property int nightCoolest: 6000
    property int nightWarmest: 2500

    // Lowest brightness the shell sets (0–1), so the panel never goes fully dark.
    property real brightnessMin: 0.05

    // Most notifications kept in the notification center; older ones are dropped.
    property int notificationLimit: 50
    // Popups (#119): how long one stays (ms; hover pauses it, critical ones stay until
    // dismissed), and how many stack at once (newest on top; older ones only drop off
    // the stack, they stay in the center).
    property int notificationPopupTimeout: 5000
    property int notificationPopupMax: 3

    // Power card actions (cards.md → Power), each a command run detached, at once,
    // with no confirmation. Lock: Satsuma's own lock screen (#76).
    property list<string> lockCommand: ["qs", "-p", "/home/alex/projects/satsuma/shell", "ipc", "call", "satsuma", "lock"]
    // Lua config (0.55+): dispatchers are hl.dsp.*, run through `hyprctl eval`.
    property list<string> logoutCommand: ["hyprctl", "eval", "hl.dispatch(hl.dsp.exit())"]
    property list<string> suspendCommand: ["systemctl", "suspend"]
    property list<string> rebootCommand: ["systemctl", "reboot"]
    property list<string> shutdownCommand: ["systemctl", "poweroff"]

    // Lock screen (#76): the PAM service that checks the password, and the wallpaper
    // drawn behind it ("" = the plain `scrim` colour): the one picked in waypaper
    // (#121), else `defaultWallpaper`.
    property string lockPamService: "login"
    property string defaultWallpaper: "/home/alex/wps/kaiju.png"
    readonly property string wallpaper: picked.wallpaper !== "" ? picked.wallpaper : defaultWallpaper

    // Theme-sync's palette (#125): the accent and the colour for marks on it, "" = the
    // designed ones (Theme falls back). Written by scripts/satsuma-theme, read live.
    readonly property string accent: picked.accent
    readonly property string textOnAccent: picked.textOnAccent

    readonly property string paletteFile: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/satsuma/theme/palette.json"

    // Read palette.json again: satsuma-theme calls this over IPC (`satsuma
    // reloadTheme`) after writing it, because the watch can't see a file that didn't
    // exist at load, or one replaced by a rename.
    function reloadTheme(): void {
        picked.reload();
    }

    // palette.json: { "roles": { "primary", "on_primary", … }, "wallpaper", … }.
    // Missing, unreadable or malformed: all "" (the defaults). The two colours only
    // count as a pair.
    FileView {
        id: picked

        property string accent: ""
        property string textOnAccent: ""
        property string wallpaper: ""

        function parse(): void {
            let d = {};
            try {
                d = JSON.parse(picked.text()) ?? {};
            } catch (e) {
                d = {};
            }
            const hex = c => typeof c === "string" && /^#[0-9a-fA-F]{6}$/.test(c);
            const valid = hex(d.roles?.primary) && hex(d.roles?.on_primary);
            picked.accent = valid ? d.roles.primary : "";
            picked.textOnAccent = valid ? d.roles.on_primary : "";
            picked.wallpaper = typeof d.wallpaper === "string" ? d.wallpaper : "";
        }

        path: root.paletteFile
        watchChanges: true
        onFileChanged: reload()
        onLoaded: parse()
        onLoadFailed: {
            picked.accent = "";
            picked.textOnAccent = "";
            picked.wallpaper = "";
        }
    }

    // Apps on the arc launcher, by desktop entry id (the .desktop file name without
    // ".desktop"; design doc §6 Q3). Empty: the slot shows but does nothing.
    property string browser: "zen" // Zen Browser (Alex, #32 Q4)
    property string terminal: "kitty"
    property string filebrowser: "thunar"
    property string musicplayer: "spotify-launcher"
    property string settings: ""

    // The arc's slots, left → right (bar-active.md → Arc launcher).
    readonly property list<var> launcherApps: [
        { icon: "globe", app: browser },
        { icon: "terminal", app: terminal },
        { icon: "folder", app: filebrowser },
        { icon: "music", app: musicplayer },
        { icon: "settings", app: settings }
    ]
}
