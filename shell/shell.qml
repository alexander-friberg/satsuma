import Quickshell
import Quickshell.Io
import QtQuick
import qs.config
import qs.theme
import qs.modules
import qs.services

// Satsuma entry point. Modules (cards, launcher) are added here by later issues.
Scope {
    Bar {}
    Overlay {}
    CardHost {}
    Launcher {}
    LockScreen {}
    NotificationPopups {}

    // Keybinds reach the shell here (design doc §4.4, §6 Q1):
    // qs -p shell/ ipc call satsuma toggleOverlay
    // qs -p shell/ ipc call satsuma toggleLauncher  (SUPER + Space, §6 Q2)
    IpcHandler {
        target: "satsuma"

        // Lock the session (power card → Lock, #76).
        function lock(): void {
            ShellState.lock();
        }

        // Show / hide the lock screen's look without locking (testing, #76).
        function previewLock(): void {
            ShellState.lockPreview = !ShellState.lockPreview;
        }

        function toggleLauncher(): void {
            ShellState.toggleLauncher(Workspaces.focusedName);
        }

        // Open / close a card from a key (power, bluetooth, wifi; #32).
        function toggleCard(kind: string): void {
            ShellState.toggleCard(kind);
        }

        function toggleOverlay(): void {
            ShellState.toggle();
        }

        // Re-read the picked accent and wallpaper (scripts/set-wallpaper.sh, #121).
        function reloadTheme(): void {
            Config.reloadTheme();
        }
    }

    // Touch the singletons so a broken config or theme fails at startup.
    Component.onCompleted: console.debug("satsuma: reducedMotion =", Config.reducedMotion,
        "durations =", Theme.durFast, Theme.durNormal, Theme.durMax, Theme.stagger,
        "icon =", Theme.icon("wifi"))
}
