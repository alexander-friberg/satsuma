pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Screen brightness and night mode (design doc §3.3: click toggles night mode,
// scroll ±5%; cards.md → Brightness, warmth slider while night mode is on). Data
// only: no visuals.
//
// Brightness: brightnessctl, re-read on every backlight change event from udev, so
// keyboard keys and other tools show up live. Without a backlight (desktop
// monitors) `present` is false and nothing errors.
// Night mode: hyprsunset over `hyprctl hyprsunset`. hyprsunset can't report
// whether it is in identity mode, so the state is kept here, in
// PersistentProperties: it survives shell reloads. On first start the shell
// doesn't touch hyprsunset.
Singleton {
    id: root

    readonly property bool present: internal.present
    // 0–1.
    readonly property real level: internal.level
    readonly property bool nightMode: persist.nightMode
    // 0–1: 0 → Config.nightCoolest, 1 → Config.nightWarmest.
    readonly property real warmth: persist.warmth

    function setLevel(v: real): void {
        if (!root.present)
            return;
        const pct = Math.round(Math.max(Config.brightnessMin, Math.min(1, v)) * 100);
        setter.command = ["brightnessctl", "-q", "-c", "backlight", "set", pct + "%"];
        setter.running = true;
        internal.level = pct / 100; // shown at once; the udev event confirms it
    }

    function setNightMode(on: bool): void {
        persist.nightMode = on;
        root.applyNight();
    }

    function toggleNightMode(): void {
        root.setNightMode(!persist.nightMode);
    }

    function setWarmth(w: real): void {
        persist.warmth = Math.max(0, Math.min(1, w));
        if (persist.nightMode)
            root.applyNight();
    }

    // Kelvin for a warmth (pure, for tests).
    function kelvin(w: real): int {
        return Math.round(Config.nightCoolest - w * (Config.nightCoolest - Config.nightWarmest));
    }

    function applyNight(): void {
        sunset.command = persist.nightMode
            ? ["hyprctl", "hyprsunset", "temperature", root.kelvin(persist.warmth).toString()]
            : ["hyprctl", "hyprsunset", "identity"];
        sunset.running = true;
    }

    // Parse `brightnessctl -m` ("device,class,current,percent,max"). Pure, for tests.
    function parse(line: string): var {
        const f = line.trim().split(",");
        if (f.length < 5 || f[1] !== "backlight")
            return null;
        const current = parseInt(f[2]);
        const max = parseInt(f[4]);
        return max > 0 ? { level: current / max } : null;
    }

    QtObject {
        id: internal

        property bool present: false
        property real level: 0
    }

    PersistentProperties {
        id: persist

        reloadableId: "satsumaBrightness"
        property bool nightMode: false
        property real warmth: 0.5
    }

    Process {
        id: reader

        command: ["brightnessctl", "-m", "-c", "backlight"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const r = root.parse(this.text);
                internal.present = r !== null;
                internal.level = r ? r.level : 0;
            }
        }
        // No backlight: brightnessctl exits 1 and prints nothing on stdout.
        onExited: code => {
            if (code !== 0)
                internal.present = false;
        }
    }

    // One line per backlight change (keys, brightnessctl, other tools).
    Process {
        id: watcher

        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        running: internal.present
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("backlight"))
                    reader.running = true;
            }
        }
    }

    Process {
        id: setter
    }

    Process {
        id: sunset
    }
}
