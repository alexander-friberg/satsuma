pragma Singleton

import QtQuick
import Quickshell

// User settings (design doc §4.3.4). Change values here, not in components.
Singleton {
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
    // drawn behind it ("" = the plain `scrim` colour). Same file as hyprpaper.conf (#32 Q3).
    property string lockPamService: "login"
    property string wallpaper: "/home/alex/wps/kaiju.png"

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
