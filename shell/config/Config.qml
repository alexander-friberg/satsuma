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

    // Apps on the arc launcher. Empty until design doc §6 Q3 is decided.
    property list<var> launcherApps: []
}
